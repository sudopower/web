#!/usr/bin/env bash
# Shrink phone photos before they go into git: upright, long edge 2000px,
# all metadata (GPS included) stripped, JPEG q76. Hugo makes the WebP sizes
# at build time, so this one file per photo is all the repo keeps.
#
#   scripts/prep-photos.sh content/travel/italy IMG_1234.jpg IMG_1235.HEIC ...
#
# Needs ImageMagick (brew install imagemagick). Output keeps the input's base
# name, lowercased, as .jpg; rename to something descriptive after.
set -euo pipefail
dest=${1:?usage: prep-photos.sh <post-dir> <photo>...}; shift
im=$(command -v magick || command -v convert)
for f in "$@"; do
  base=$(basename "${f%.*}" | tr '[:upper:]' '[:lower:]')
  out="$dest/$base.jpg"
  "$im" "$f" -auto-orient -resize '2000x2000>' -strip -sampling-factor 4:2:0 \
    -interlace JPEG -quality 76 "$out"
  printf '%-40s %6s KB\n' "$out" "$(( $(wc -c <"$out") / 1024 ))"
done
