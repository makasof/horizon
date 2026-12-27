#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Publishes this repository's source and its APK as a GitHub release.
#
# Run it in a clone with push access to the target repository (a credential helper or a
# token), and with either the GitHub CLI (`gh`) or GH_TOKEN for the release upload:
#
#   scripts/publish-github.sh [APK] [TAG]
#   PUBLISH_DRY_RUN=1 scripts/publish-github.sh ../download/iDroid-iOS-remaster.apk v1.0.0
#
# The push is a --force push of the current branch to the target's main: it replaces that
# branch, so run it on the branch you mean to publish. With no APK argument the script looks
# in download/ and app/build/outputs/apk/.

set -euo pipefail

REPO_SLUG="makasof/horizon"
REMOTE="horizon"
APK="${1:-}"
TAG="${2:-v1.0.0}"
DRY_RUN="${PUBLISH_DRY_RUN:-0}"

if [ -z "$APK" ]; then
  for cand in download/*.apk app/build/outputs/apk/*/*.apk ./*.apk; do
    if [ -f "$cand" ]; then APK="$cand"; break; fi
  done
fi
if [ -z "$APK" ] || [ ! -f "$APK" ]; then
  echo "usage: $0 [APK] [TAG]" >&2
  exit 2
fi

# The checksum goes next to the APK and into the release notes.
if command -v sha256sum >/dev/null 2>&1; then
  SHA="$(sha256sum "$APK" | awk '{print $1}')"
else
  SHA="$(shasum -a 256 "$APK" | awk '{print $1}')"
fi
printf '%s  %s\n' "$SHA" "$(basename "$APK")" > "$APK.sha256"

BRANCH="$(git rev-parse --abbrev-ref HEAD)"
COMMIT="$(git rev-parse --short HEAD)"
echo "APK    $APK ($(du -h "$APK" | cut -f1), sha256 $SHA)"
echo "Branch $BRANCH at $COMMIT -> https://github.com/$REPO_SLUG main"

if ! git remote get-url "$REMOTE" >/dev/null 2>&1; then
  git remote add "$REMOTE" "https://github.com/$REPO_SLUG.git"
fi

if [ "$DRY_RUN" = 1 ]; then
  echo "dry run: git push $REMOTE HEAD:refs/heads/main --force"
  echo "dry run: release $TAG with $(basename "$APK") and $APK.sha256"
  exit 0
fi

git push "$REMOTE" "HEAD:refs/heads/main" --force

NOTES="$(mktemp)"
trap 'rm -f "$NOTES"' EXIT
{
  echo "iOS-only iDroid remaster: iOS 27.2.1 on iPhone 14, arm64, minSdk 26, targetSdk 37."
  echo
  echo '```'
  cat "$APK.sha256"
  echo '```'
  echo
  echo "Built from $COMMIT. A development build signed with the debug key: it does not install"
  echo "over the official app. Not measured on a device: no frame-rate or stability number backs it."
} > "$NOTES"

if command -v gh >/dev/null 2>&1; then
  gh release create "$TAG" --repo "$REPO_SLUG" --target main \
    --title "iDroid iOS remaster $TAG" --notes-file "$NOTES" "$APK"
else
  : "${GH_TOKEN:?set GH_TOKEN, or install the GitHub CLI (https://cli.github.com)}"
  python3 - "$REPO_SLUG" "$TAG" "$APK" "$NOTES" <<'PY'
import json, os, sys, urllib.parse, urllib.request

slug, tag, apk, notes = sys.argv[1:5]
token = os.environ["GH_TOKEN"]
name = os.path.basename(apk)


def call(url, data=None, content_type=None):
    req = urllib.request.Request(url, data=data, method="POST" if data else "GET")
    req.add_header("Authorization", "Bearer " + token)
    req.add_header("Accept", "application/vnd.github+json")
    if content_type:
        req.add_header("Content-Type", content_type)
    with urllib.request.urlopen(req) as r:
        return json.load(r)


api = "https://api.github.com/repos/" + slug
release = call(
    api + "/releases",
    json.dumps(
        {
            "tag_name": tag,
            "target_commitish": "main",
            "name": "iDroid iOS remaster " + tag,
            "body": open(notes).read(),
        }
    ).encode(),
    "application/json",
)
upload = release["upload_url"].split("{")[0] + "?name=" + urllib.parse.quote(name)
call(upload, open(apk, "rb").read(), "application/vnd.android.package-archive")
print(release["html_url"])
PY
fi
