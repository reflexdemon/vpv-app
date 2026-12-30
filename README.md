# vpv-app

Static site for **Relax Clock Dreamer** (`io.vpv.relaxclockdreamer`), published with GitHub Pages from the `docs/` folder on `main`.

## Publish

```bash
./publish.sh
```

Syncs screenshots and the app icon from `~/AndroidStudioProjects/RelaxClockDreamer`, commits `docs/`, and pushes to `origin main`. Use `./publish.sh --dry-run` to preview, `./publish.sh -m "message"` for a custom commit message, or `APP_DIR=/path/to/app ./publish.sh` to point at another checkout.

In GitHub, set **Settings → Pages → Build and deployment → Deploy from a branch → `main` / `/docs`**.
