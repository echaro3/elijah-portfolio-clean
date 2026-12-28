#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
npm ci --no-audit --no-fund
npm run build
(cd transitionplanner && npm ci --no-audit --no-fund && npm test && npm run build)
rm -rf cf-dist
mkdir -p cf-dist/transitionplanner
cp -a dist/. cf-dist/
cp -a transitionplanner/dist/. cf-dist/transitionplanner/
# The existing 4K media asset exceeds the 25 MiB Workers static asset cap.
# Preserve the path, resolution and audio while reducing the delivery bitrate.
if [ "$(wc -c < cf-dist/futuristic-banner.mp4)" -gt 26214400 ]; then
  FFMPEG="$(command -v ffmpeg || true)"
  if [ -z "$FFMPEG" ]; then
    TOOL_DIR="$(mktemp -d)"
    trap 'rm -rf "$TOOL_DIR"' EXIT
    npm install --prefix "$TOOL_DIR" --no-save --no-package-lock --no-audit --no-fund @ffmpeg-installer/ffmpeg@1.1.0
    FFMPEG="$(node -p "require(process.argv[1]).path" "$TOOL_DIR/node_modules/@ffmpeg-installer/ffmpeg")"
  fi
  "$FFMPEG" -hide_banner -loglevel error -y -i public/futuristic-banner.mp4 -c:v libx264 -preset veryfast -b:v 9M -maxrate 10M -bufsize 10M -c:a aac -b:a 128k -movflags +faststart cf-dist/futuristic-banner.mp4
fi
for route in charostudios charostudios/shop charostudios/drop/the-alien charostudios/concepts charostudios/archive charostudios/about; do
  mkdir -p "cf-dist/$route"
  cp cf-dist/index.html "cf-dist/$route/index.html"
done
if find cf-dist -type f -size +26214400c -print | grep -q .; then
  echo 'A Cloudflare static asset exceeds the 25 MiB limit.' >&2
  exit 1
fi
