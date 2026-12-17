#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../JadwalSholatGarmin"
: "${GARMIN_KEY:?Set GARMIN_KEY to the absolute path of your private DER key}"
[[ $GARMIN_KEY == /* && -s $GARMIN_KEY ]] || { echo "Gunakan path absolut kunci DER" >&2; exit 1; }
mkdir -p bin
output="$PWD/bin/JadwalSholatIndonesia.iq"
if [[ ${GARMIN_DEVICES:-all} != all ]]; then
    # Export a deliberate subset without changing the project's manifest.
    tmp=$(mktemp -d)
    trap 'rm -rf -- "$tmp"' EXIT
    read -r -a devices <<< "$GARMIN_DEVICES"
    python3 ../tools/select_devices.py "$tmp/project" "${devices[@]}"
    output="$PWD/bin/JadwalSholatIndonesia-subset.iq"
    cd "$tmp/project"
fi
monkeyc -e -r -f monkey.jungle -y "$GARMIN_KEY" -o "$output"
