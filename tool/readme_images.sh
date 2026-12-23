#!/bin/bash
# AHC Diary
# Copyright (C) 2026 The AHC Diary authors
# SPDX-License-Identifier: GPL-3.0-or-later
# This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

# Снимките от tool/snimki_readme_test.dart и иконата стават WebP в docs/images.
# Искат се ImageMagick и cwebp.
set -euo pipefail
cd "$(dirname "$0")/.."
in=build/readme out=docs/images
mkdir -p $out
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT

# Телефоните се режат със закръглени ъгли; фонът остава прозрачен, за да стои
# добре и в светлата, и в тъмната тема.
for name in today episode calendar treatment report emergency; do
  magick $in/$name.png \( +clone -alpha extract -fill black -colorize 100 \
    -fill white -draw 'roundrectangle 0,0 779,1687 56,56' \) \
    -alpha off -compose CopyOpacity -composite "$tmp/$name.png"
done

magick -background none "$tmp/today.png" "$tmp/episode.png" "$tmp/calendar.png" \
  -splice 48x0 +append -chop 48x0 -resize 1600x "$tmp/hero.png"
cwebp -quiet -q 82 "$tmp/hero.png" -o $out/app-overview.webp
for name in treatment report emergency; do
  cwebp -quiet -q 82 -resize 600 0 "$tmp/$name.png" -o $out/$name.webp
done

# Иконата на приложението, със закръглени ъгли.
magick -background none -density 512 tool/icon/icon.svg -resize 512x512 \
  \( +clone -alpha extract -fill black -colorize 100 -fill white \
  -draw 'roundrectangle 0,0 511,511 112,112' \) \
  -alpha off -compose CopyOpacity -composite "$tmp/icon.png"
cwebp -quiet -lossless -resize 256 0 "$tmp/icon.png" -o $out/icon.webp
