#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p assets/fonts
FONT_ROOT=https://raw.githubusercontent.com/notofonts/noto-fonts/ffebf8c1ee449e544955a7e813c54f9b73848eac
for weight in Regular Bold; do
  curl --fail --silent --show-error --location --retry 3 "$FONT_ROOT/hinted/ttf/NotoSans/NotoSans-$weight.ttf" -o "assets/fonts/NotoSans-$weight.ttf"
done
curl --fail --silent --show-error --location --retry 3 "$FONT_ROOT/LICENSE" -o assets/fonts/OFL.txt
if [ ! -d android ]; then
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  flutter create --no-pub --platforms=android --org com.ikanos --project-name mep_toolbox "$tmp/mep_toolbox"
  cp -R "$tmp/mep_toolbox/android" .
fi
python3 scripts/brand_android.py
