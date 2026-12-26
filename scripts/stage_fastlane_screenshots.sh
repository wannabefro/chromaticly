#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$ROOT/marketing/appstore/rendered"
DST="$ROOT/fastlane/screenshots"

rm -rf "$DST"

PAIRS=(
  "en-GB:en-GB"
  "en-US:en-US"
  "fr:fr-FR"
  "de:de-DE"
  "es:es-ES"
  "ja:ja"
  "zh-Hant:zh-Hant"
  "zh-Hans:zh-Hans"
)

COUNT=0
for PAIR in "${PAIRS[@]}"; do
  SRC_LOC="${PAIR%%:*}"
  ASC_LOC="${PAIR##*:}"
  mkdir -p "$DST/$ASC_LOC"

  for IDX in 01 02 03 04 05; do
    PHONE_FILE=$(ls "$SRC/$SRC_LOC/chromaticly-${IDX}-"*"-iphone69-${SRC_LOC}.png")
    IPAD_FILE=$(ls "$SRC/$SRC_LOC/chromaticly-${IDX}-"*"-ipad13-${SRC_LOC}.png")

    cp "$PHONE_FILE" "$DST/$ASC_LOC/${IDX}_iphone69_$(basename "$PHONE_FILE")"
    cp "$IPAD_FILE" "$DST/$ASC_LOC/${IDX}_ipad13_$(basename "$IPAD_FILE")"
    COUNT=$((COUNT + 2))
  done
done

echo "Staged $COUNT screenshots across ${#PAIRS[@]} locales in $DST"
