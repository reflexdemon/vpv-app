# vpv-app

Static site for **Relax Clock Dreamer** (`io.vpv.relaxclockdreamer`), published with GitHub Pages from the `docs/` folder on `main`.

## Publish

```bash
./publish.sh
```

Syncs screenshots and the app icon from `~/AndroidStudioProjects/RelaxClockDreamer`, commits `docs/`, and pushes to `origin main`. Use `./publish.sh --dry-run` to preview, `./publish.sh -m "message"` for a custom commit message, or `APP_DIR=/path/to/app ./publish.sh` to point at another checkout.

In GitHub, set **Settings → Pages → Build and deployment → Deploy from a branch → `main` / `/docs`**.

## Pre-release tester signup

The form on the site writes to the `prerelease_testers` collection in Firebase project `clock-weather-ambient-32822` (document ID = lowercase email, fields `email` and server `createdAt`). `firestore.rules` allows only validated creates; no reads, updates, or deletes. To update rules:

```bash
npx -y firebase-tools@latest deploy --only firestore:rules --project clock-weather-ambient-32822
```
