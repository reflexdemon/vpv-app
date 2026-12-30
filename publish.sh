#!/usr/bin/env bash
# Sync Relax Clock Dreamer screenshots and app icon into docs/, commit,
# and publish to GitHub Pages (source: main branch / docs folder).
#
# Usage:
#   ./publish.sh                     sync, commit, and push to origin main
#   ./publish.sh -m "Update site"    custom commit message
#   ./publish.sh --dry-run           show what would happen without changing anything
#
# Override with env vars: APP_DIR, REMOTE, BRANCH, COMMIT_MSG, SITE_URL
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

APP_DIR="${APP_DIR:-$HOME/AndroidStudioProjects/RelaxClockDreamer}"
REMOTE="${REMOTE:-origin}"
BRANCH="${BRANCH:-main}"
SITE_URL="${SITE_URL:-https://reflexdemon.github.io/vpv-app/}"
DOCS_DIR="$ROOT_DIR/docs"
SHOTS_SRC="$APP_DIR/playstore/screenshots"
ICON_SRC="$APP_DIR/app/src/main/ic_launcher-playstore.png"

DRY_RUN=0
COMMIT_MSG="${COMMIT_MSG:-}"
while [ $# -gt 0 ]; do
    case "$1" in
        --dry-run|-n) DRY_RUN=1; shift ;;
        -m|--message)
            if [ $# -lt 2 ]; then
                echo "Error: $1 requires a message." >&2
                exit 2
            fi
            COMMIT_MSG="$2"; shift 2 ;;
        -h|--help)
            sed -n '2,11p' "${BASH_SOURCE[0]}"
            exit 0 ;;
        *) echo "Error: Unknown option: $1 (try --help)" >&2; exit 2 ;;
    esac
done
COMMIT_MSG="${COMMIT_MSG:-Publish site update ($(date '+%Y-%m-%d %H:%M'))}"

run() {
    if [ "$DRY_RUN" -eq 1 ]; then
        echo "==> [dry-run] $*"
    else
        echo "==> $*"
        "$@"
    fi
}

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "Error: Not a git repository: $ROOT_DIR" >&2
    exit 1
fi
CURRENT_BRANCH="$(git rev-parse --abbrev-ref HEAD)"
if [ "$CURRENT_BRANCH" != "$BRANCH" ]; then
    echo "Error: Checked out branch is '$CURRENT_BRANCH', expected '$BRANCH'." >&2
    echo "       Switch branches or set BRANCH to override." >&2
    exit 1
fi
if [ ! -d "$DOCS_DIR" ]; then
    echo "Error: docs/ folder not found: $DOCS_DIR" >&2
    exit 1
fi
if [ ! -d "$SHOTS_SRC" ]; then
    echo "Error: Screenshots folder not found: $SHOTS_SRC (set APP_DIR if needed)" >&2
    exit 1
fi
if [ ! -f "$ICON_SRC" ]; then
    echo "Error: App icon not found: $ICON_SRC" >&2
    exit 1
fi

shopt -s nullglob
SHOTS=("$SHOTS_SRC"/*.png)
if [ ${#SHOTS[@]} -eq 0 ]; then
    echo "Error: No PNG screenshots found in $SHOTS_SRC" >&2
    exit 1
fi

echo "==> Syncing ${#SHOTS[@]} screenshots and app icon into docs/"
if [ "$DRY_RUN" -eq 0 ]; then
    mkdir -p "$DOCS_DIR/screenshots"
    cp "${SHOTS[@]}" "$DOCS_DIR/screenshots/"
    cp "$ICON_SRC" "$DOCS_DIR/app-icon.png"
fi

run git add -- docs
if [ "$DRY_RUN" -eq 0 ] && git diff --cached --quiet -- docs; then
    echo "==> No site changes to commit."
else
    run git commit -m "$COMMIT_MSG" -- docs
fi

run git push "$REMOTE" "HEAD:$BRANCH"
echo "==> Published: $SITE_URL"
