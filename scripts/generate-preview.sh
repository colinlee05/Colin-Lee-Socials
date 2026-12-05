#!/usr/bin/env bash
# Render preview-image.svg to preview-image.png (1200x630).
# Requires rsvg-convert (librsvg2-bin) and Inter, which the SVG uses.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

if ! command -v rsvg-convert >/dev/null 2>&1; then
  echo "error: rsvg-convert not found. Install librsvg2-bin." >&2
  exit 1
fi

if ! command -v fc-list >/dev/null 2>&1; then
  echo "error: fc-list not found. Install fontconfig." >&2
  exit 1
fi
# pipefail would treat grep -q's early exit (SIGPIPE in fc-list) as failure
# even when Inter is installed.
set +o pipefail
if ! fc-list : family | grep -qx "Inter"; then
  echo "error: the Inter font is not installed (preview-image.svg uses Inter)." >&2
  exit 1
fi
set -o pipefail

rsvg-convert \
  --width 1200 \
  --height 630 \
  preview-image.svg \
  --output preview-image.png

python3 - << 'PY'
import struct
import pathlib

path = pathlib.Path("preview-image.png")
data = path.read_bytes()
if data[:8] != b"\x89PNG\r\n\x1a\n":
    raise SystemExit("error: output is not a PNG")
width, height = struct.unpack(">II", data[16:24])
if (width, height) != (1200, 630):
    raise SystemExit(f"error: expected 1200x630, got {width}x{height}")
print(f"wrote preview-image.png {width}x{height} ({path.stat().st_size} bytes)")
PY
