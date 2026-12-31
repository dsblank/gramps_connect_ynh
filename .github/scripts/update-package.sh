#!/bin/bash
# Points this package at the tiny-host image of the latest Gramps Connect
# release. (Kept out of scripts/, which YunoHost runs on the server.)
#
# Each release of dsblank/gramps-connect starts a tiny-host image build on
# the release's commit, tagged tiny-host-<commit>. This script:
#
#   1. finds the latest release (vX.Y.Z) and the commit it was made from;
#   2. stops if the package already has that version;
#   3. stops if that commit's image isn't published yet (a later run picks
#      it up);
#   4. sets the image tag and digest in scripts/_common.sh and the version
#      in manifest.toml, as X.Y.Z~ynh1.
#
# It only edits files; the workflow checks and commits them. Everything it
# reads is public, so it needs no token.
#
# Environment (optional):
#   VERSION    release version to use, e.g. 1.34.0 (default: the latest)
set -euo pipefail

REPO=dsblank/gramps-connect
IMAGE=dsblank/gramps-connect
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
COMMON="$ROOT/scripts/_common.sh"
MANIFEST="$ROOT/manifest.toml"

api() { curl -fsSL -H "Accept: application/vnd.github+json" "https://api.github.com/repos/$REPO/$1"; }
json() { python3 -c "import json,sys; print(json.load(sys.stdin)$1)"; }

if [ -z "${VERSION:-}" ]; then
    tag=$(api releases/latest | json "['tag_name']")
    VERSION="${tag#v}"
fi
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Not a release version: '$VERSION'" >&2; exit 1; }

current=$(sed -n 's/^version = "\([^~"]*\)~ynh[0-9]*"$/\1/p' "$MANIFEST")
[ -n "$current" ] || { echo "Couldn't read the version in $MANIFEST" >&2; exit 1; }
echo "Release: $VERSION; package has: $current"
if [ "$VERSION" = "$current" ]; then
    echo "The package is up to date."
    exit 0
fi

sha=$(api "commits/v$VERSION" | json "['sha']") ||
    { echo "Couldn't find $REPO's tag v$VERSION." >&2; exit 1; }
echo "Looking for $IMAGE:tiny-host-$sha"

token=$(curl -fsSL "https://ghcr.io/token?scope=repository:$IMAGE:pull" | json "['token']")
digest=$(curl -sSI -H "Authorization: Bearer $token" \
    -H "Accept: application/vnd.oci.image.index.v1+json" \
    "https://ghcr.io/v2/$IMAGE/manifests/tiny-host-$sha" |
    tr -d '\r' | awk 'tolower($1) == "docker-content-digest:" {print $2}')
if [ -z "$digest" ]; then
    echo "The image isn't published yet; trying again on the next run."
    exit 0
fi

# Both architectures in the manifest must be in it.
arches=$(curl -fsSL -H "Authorization: Bearer $token" \
    -H "Accept: application/vnd.oci.image.index.v1+json" \
    "https://ghcr.io/v2/$IMAGE/manifests/$digest" |
    python3 -c "import json,sys; print(' '.join(sorted(m['platform']['architecture'] for m in json.load(sys.stdin)['manifests'] if m['platform']['os'] == 'linux')))")
if [ "$arches" != "amd64 arm64" ]; then
    echo "The image has architectures '$arches', not 'amd64 arm64'; not using it." >&2
    exit 1
fi

sed -i -e "s|^image_tag=.*|image_tag=\"tiny-host-$VERSION\"|" \
    -e "s|^image_digest=.*|image_digest=\"$digest\"|" "$COMMON"
sed -i "s|^version = .*|version = \"$VERSION~ynh1\"|" "$MANIFEST"

# Check that every line was really there to change.
grep -qxF "image_tag=\"tiny-host-$VERSION\"" "$COMMON" &&
    grep -qxF "image_digest=\"$digest\"" "$COMMON" &&
    grep -qxF "version = \"$VERSION~ynh1\"" "$MANIFEST" ||
    { echo "Couldn't update the package files." >&2; exit 1; }
bash -n "$COMMON"
python3 -c "import sys,tomllib; tomllib.load(open(sys.argv[1], 'rb'))" "$MANIFEST"

echo "Package now: $VERSION~ynh1, tiny-host-$VERSION@$digest"
if [ -n "${GITHUB_OUTPUT:-}" ]; then
    echo "version=$VERSION" >> "$GITHUB_OUTPUT"
fi
