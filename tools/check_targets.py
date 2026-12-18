"""Check the SDK target list against the project and optionally installed profiles."""
import argparse
from collections import Counter
import csv
import json
import xml.etree.ElementTree as ET
from pathlib import Path

root = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument('--devices', type=Path, help='ConnectIQ/Devices directory')
parser.add_argument('--api', choices=['3.4','5.2','6.0'], help='List only IDs for this API family')
parser.add_argument('--strict', action='store_true', help='Fail if selected profiles are missing')
args = parser.parse_args()
if args.strict and not args.devices:
    parser.error('--strict requires --devices')
with (root / 'store/targets.tsv').open(encoding='utf-8') as f:
    rows = list(csv.DictReader(f, delimiter='\t'))
products = ET.parse(root / 'JadwalSholatGarmin/manifest.xml').findall('.//{*}product')
ids = [p.attrib['id'] for p in products]
targets = {row['id']: row['api'] for row in rows}
if sorted(ids) != sorted(targets) or len(rows) != len(targets):
    raise SystemExit('Duplicate or mismatched target IDs')
if targets.get('fr55') != '3.4' or targets.get('fr165') != '5.2' or Counter(targets.values()) != {'3.4':23, '5.2':28, '6.0':36}:
    raise SystemExit('Unexpected API family')
if args.api:
    targets = {key:value for key,value in targets.items() if value == args.api}
    print(' '.join(sorted(targets)))
else:
    print(len(ids), 'targets match manifest')
if args.devices:
    available = []
    for device, version in targets.items():
        path = args.devices / device / 'compiler.json'
        if not path.exists():
            continue
        profile = json.loads(path.read_text(encoding='utf-8'))
        versions = {'.'.join(p['connectIQVersion'].split('.')[:2]) for p in profile['partNumbers']}
        types = {a['type'] for a in profile['appTypes']}
        if (profile['deviceId'] != device or version not in versions or 'glance' not in types
                or not types.intersection({'watchApp', 'widget'})):
            raise SystemExit(f'Review profile {device} for API {version}')
        available.append(device)
    print('Available:', ' '.join(available))
    print('Missing:', ' '.join(sorted(set(targets) - set(available))))
    if args.strict and len(available) != len(targets):
        raise SystemExit(1)
