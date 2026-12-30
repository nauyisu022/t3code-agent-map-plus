#!/usr/bin/env bash
set -euo pipefail

# Build Agent Map Plus custom frontend from pingdotgg/t3code source + layered patches.
#
# Usage:
#   ./scripts/build.sh [--tag v0.1.19-nightly.20261230.7005] [--install]
#
# Options:
#   --tag <git-tag>   Target pingdotgg/t3code tag (default: v0.1.19-nightly.20261230.7005)
#   --install         Copy built static files directly into ~/.t3-extensions/active
#   --keep-work       Keep temporary .build/t3code directory for debugging

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
T3_TAG="v0.1.19-nightly.20261230.7005"
DO_INSTALL=false
KEEP_WORK=false

while [[ $# -gt 0 ]]; do
  case "$1" in
    --tag)
      T3_TAG="$2"
      shift 2
      ;;
    --install)
      DO_INSTALL=true
      shift
      ;;
    --keep-work)
      KEEP_WORK=true
      shift
      ;;
    -h|--help)
      sed -n '3,14p' "$0"
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 1
      ;;
  esac
done

WORK_DIR="$ROOT_DIR/.build/t3code"
OUT_DIR="$ROOT_DIR/dist"
ARCHIVE="$OUT_DIR/agent-map-plus.tar.gz"

mkdir -p "$ROOT_DIR/.build" "$OUT_DIR"
rm -rf "$WORK_DIR"

echo "==> Cloning pingdotgg/t3code ($T3_TAG)..."
git clone --depth 1 --branch "$T3_TAG" https://github.com/pingdotgg/t3code.git "$WORK_DIR"

echo "==> Applying layered patches..."
for patch in "$ROOT_DIR"/patches/*.patch; do
  echo "    applying $(basename "$patch")"
  git -C "$WORK_DIR" apply "$patch"
done

echo "==> Installing dependencies..."
export COREPACK_ENABLE_DOWNLOAD_PROMPT=0
(cd "$WORK_DIR" && pnpm install --frozen-lockfile)

echo "==> Building apps/web..."
(cd "$WORK_DIR/apps/web" && VITE_HTTP_URL= VITE_WS_URL= pnpm exec vp build)

echo "==> Packaging archive (excluding source maps)..."
STAGE_DIR="$ROOT_DIR/.build/stage"
rm -rf "$STAGE_DIR"
cp -R "$WORK_DIR/apps/web/dist" "$STAGE_DIR"
find "$STAGE_DIR" -name '*.map' -delete

tar -czf "$ARCHIVE" -C "$STAGE_DIR" .

if command -v shasum >/dev/null 2>&1; then
  SHA256="$(shasum -a 256 "$ARCHIVE" | awk '{print $1}')"
else
  SHA256="$(sha256sum "$ARCHIVE" | awk '{print $1}')"
fi

echo "==> Built: $ARCHIVE"
echo "==> SHA256: $SHA256"

if [[ "$DO_INSTALL" == true ]]; then
  TARGET="$HOME/.t3-extensions/active"
  echo "==> Installing to $TARGET..."
  mkdir -p "$TARGET"
  find "$TARGET" -mindepth 1 -maxdepth 1 -exec rm -rf {} +
  cp -R "$STAGE_DIR"/. "$TARGET"/
  echo "==> Installed! In T3 Code, select: View -> Use Custom Frontend... -> $TARGET"
fi

if [[ "$KEEP_WORK" == false ]]; then
  rm -rf "$ROOT_DIR/.build"
fi
