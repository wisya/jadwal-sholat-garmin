#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../JadwalSholatGarmin"
: "${GARMIN_KEY:?Set GARMIN_KEY to the absolute path of your private DER key}"
test -s "$GARMIN_KEY" || { echo "Kunci tidak ditemukan" >&2; exit 1; }
mkdir -p bin
monkeyc -e -r -f monkey.jungle -y "$GARMIN_KEY" -o bin/JadwalSholatIndonesia.iq
