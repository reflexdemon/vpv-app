# vpv-app

Static site for **Relax Clock Dreamer** (`io.vpv.relaxclockdreamer`), published with GitHub Pages from the `docs/` folder on `main`.

## Publish

```bash
./publish.sh
```

Syncs screenshots and the app icon from `~/AndroidStudioProjects/RelaxClockDreamer`, commits `docs/`, and pushes to `origin main`. Use `./publish.sh --dry-run` to preview, `./publish.sh -m "message"` for a custom commit message, or `APP_DIR=/path/to/app ./publish.sh` to point at another checkout.

In GitHub, set **Settings → Pages → Build and deployment → Deploy from a branch → `main` / `/docs`**.

## Pre-release tester signup

The form posts to the `submitTesterSignup` HTTPS Cloud Function (`functions/index.js`), which validates the email, checks the origin and rate limit, and writes to `prerelease_testers` in Firebase project `clock-weather-ambient-32822` via the Admin SDK (document ID = lowercase email, fields `email` and server `createdAt`). No Firebase API key or credentials are in the site; `firestore.rules` denies all client access.

Requires Firebase Blaze billing to deploy the function:

```bash
npx -y firebase-tools@latest deploy --only firestore:rules,functions --project clock-weather-ambient-32822
```
