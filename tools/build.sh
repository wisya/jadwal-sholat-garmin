#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../JadwalSholatGarmin"
command -v monkeyc >/dev/null || { echo "Connect IQ SDK: monkeyc tidak tersedia di PATH" >&2; exit 1; }
key=${GARMIN_KEY:-../developer_key}
test -f "$key" || { echo 'Atur GARMIN_KEY ke berkas developer key lokal' >&2; exit 1; }
mkdir -p bin
devices=${GARMIN_DEVICES:-"fr55 fr165"}
if [[ $devices == all ]]; then
    devices=$(sed -n 's|.*<iq:product id="\([^"]*\)".*|\1|p' manifest.xml)
fi
for device in $devices; do
    [[ $device =~ ^[a-z0-9]+$ ]] && grep -Fq "<iq:product id=\"$device\"" manifest.xml || exit 2
    monkeyc -f monkey.jungle -d "$device" -y "$key" -o "bin/$device.prg" -r
    if [[ ${1:-} == --test ]]; then
        monkeyc -f monkey.jungle -d "$device" -y "$key" -o "bin/$device-test.prg" -t
        monkeydo "bin/$device-test.prg" "$device" -t
    fi
done
