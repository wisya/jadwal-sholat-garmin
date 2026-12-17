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
    cp -R source resources monkey.jungle "$tmp/"
    python3 - "$tmp/manifest.xml" <<'PY'
import os, sys, xml.etree.ElementTree as ET
ET.register_namespace("iq", "http://www.garmin.com/xml/connectiq")
tree = ET.parse("manifest.xml")
products = tree.find(".//{*}products")
selected = set(os.environ["GARMIN_DEVICES"].split())
missing = selected - {p.attrib["id"] for p in products}
if missing or not selected:
    sys.exit(f"Pilihan perangkat tidak valid: {missing}")
for product in list(products):
    if product.attrib["id"] not in selected:
        products.remove(product)
tree.write(sys.argv[1], encoding="utf-8", xml_declaration=True)
PY
    output="$PWD/bin/JadwalSholatIndonesia-subset.iq"
    cd "$tmp"
fi
monkeyc -e -r -f monkey.jungle -y "$GARMIN_KEY" -o "$output"
