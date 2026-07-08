#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Push this repository to your personal GitHub as a private backup.
#
# Prerequisites (do these once, on github.com and locally):
#   1. Create an EMPTY private repo:  https://github.com/new
#        Owner: jfmas   Name: MODIStsp   Private   (no README/.gitignore/license)
#   2. Set up SSH auth and verify:    ssh -T git@github.com   -> "Hi jfmas!"
#
# Usage:
#   bash tools/backup_to_github.sh                 # SSH, default repo
#   bash tools/backup_to_github.sh <git-remote-url># custom URL (e.g. HTTPS)
#   PUSH_TAGS=1 bash tools/backup_to_github.sh      # also push upstream tags
#
# It keeps the official rOpenSci repo as the 'upstream' remote and pushes
# 'main' plus the current feature branch to your 'origin'.
# ---------------------------------------------------------------------------
set -euo pipefail

REPO_URL="${1:-git@github.com:jfmas/MODIStsp.git}"
cd "$(dirname "$0")/.."   # repo root

CUR_BRANCH="$(git rev-parse --abbrev-ref HEAD)"
echo ">> Repo root : $(pwd)"
echo ">> Backup URL: $REPO_URL"
echo ">> Branches  : main + $CUR_BRANCH"

# Add or update the 'origin' remote to point at YOUR backup repo
if git remote get-url origin >/dev/null 2>&1; then
  echo ">> Updating existing 'origin' -> $REPO_URL"
  git remote set-url origin "$REPO_URL"
else
  echo ">> Adding 'origin' -> $REPO_URL"
  git remote add origin "$REPO_URL"
fi

echo ">> Pushing main ..."
git push -u origin main

echo ">> Pushing $CUR_BRANCH ..."
git push -u origin "$CUR_BRANCH"

if [ "${PUSH_TAGS:-0}" = "1" ]; then
  echo ">> Pushing tags ..."
  git push origin --tags
fi

echo ""
echo "Done. Your private backup:"
echo "  https://github.com/jfmas/MODIStsp"
echo "  branch with the migration: $CUR_BRANCH"
