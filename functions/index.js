const { onRequest } = require("firebase-functions/v2/https");
const { logger } = require("firebase-functions");
const { initializeApp } = require("firebase-admin");
const { getFirestore, FieldValue } = require("firebase-admin/firestore");

const db = getFirestore(initializeApp());

// Only the published GitHub Pages site (and local test server) may call this endpoint.
const ALLOWED_ORIGINS = new Set([
  "https://reflexdemon.github.io",
  "http://localhost:8766",
  "http://127.0.0.1:8766",
]);
const EMAIL_RE = /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/;

// Best-effort per-instance throttle; complements Google Cloud rate limiting.
const WINDOW_MS = 60_000;
const MAX_PER_WINDOW = 10;
const hits = new Map();

function applyCors(req, res) {
  const origin = req.headers.origin;
  if (!origin || !ALLOWED_ORIGINS.has(origin)) return false;
  res.set("Access-Control-Allow-Origin", origin);
  res.set("Vary", "Origin");
  res.set("Access-Control-Allow-Methods", "POST, OPTIONS");
  res.set("Access-Control-Allow-Headers", "Content-Type");
  res.set("Access-Control-Max-Age", "3600");
  return true;
}

function isRateLimited(req) {
  const key = req.ip || "unknown";
  const now = Date.now();
  const entry = hits.get(key);
  if (!entry || now - entry.start > WINDOW_MS) {
    hits.set(key, { start: now, count: 1 });
    return false;
  }
  entry.count += 1;
  return entry.count > MAX_PER_WINDOW;
}

exports.submitTesterSignup = onRequest(
  { region: "us-central1", maxInstances: 10 },
  async (req, res) => {
    if (!applyCors(req, res)) {
      res.status(403).json({ ok: false, error: "Origin not allowed." });
      return;
    }
    if (req.method === "OPTIONS") {
      res.status(204).end();
      return;
    }
    if (req.method !== "POST") {
      res.status(405).json({ ok: false, error: "Method not allowed." });
      return;
    }
    if (isRateLimited(req)) {
      res.status(429).json({ ok: false, error: "Too many requests. Please try again later." });
      return;
    }

    const raw = req.body && typeof req.body === "object" ? req.body.email : null;
    const email = typeof raw === "string" ? raw.trim().toLowerCase() : "";
    if (!email || email.length > 254 || !EMAIL_RE.test(email)) {
      res.status(400).json({ ok: false, error: "Please enter a valid email address." });
      return;
    }

    try {
      // Admin SDK bypasses Security Rules; rules remain deny-all for browser clients.
      // .create() fails with ALREADY_EXISTS instead of overwriting an existing signup.
      await db.collection("prerelease_testers").doc(email).create({
        email,
        createdAt: FieldValue.serverTimestamp(),
      });
      res.status(200).json({ ok: true });
    } catch (err) {
      if (err.code === 6 || err.code === "ALREADY_EXISTS") {
        res.status(409).json({ ok: false, error: "This email is already signed up." });
        return;
      }
      logger.error("Tester signup write failed", err);
      res.status(500).json({ ok: false, error: "Something went wrong. Please try again later." });
    }
  }
);
