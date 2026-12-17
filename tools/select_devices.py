"""Create a clean VS Code project for a subset of manifest products."""
import argparse
import shutil
import xml.etree.ElementTree as ET
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument("destination", type=Path, help="New project folder")
parser.add_argument("devices", nargs="+", help="IDs from store/targets.tsv")
args = parser.parse_args()
source = Path(__file__).resolve().parents[1] / "JadwalSholatGarmin"
ET.register_namespace("iq", "http://www.garmin.com/xml/connectiq")
tree = ET.parse(source / "manifest.xml")
products = tree.find(".//{*}products")
selected = set(args.devices)
missing = selected - {p.attrib["id"] for p in products}
if missing:
    parser.error("Unknown products: " + ", ".join(sorted(missing)))
for product in list(products):
    if product.attrib["id"] not in selected:
        products.remove(product)
dest = args.destination.resolve()
if dest.exists() or source in dest.parents:
    parser.error("Choose a new folder outside JadwalSholatGarmin")
dest.mkdir(parents=True)
for folder in ("source", "resources"):
    shutil.copytree(source / folder, dest / folder)
shutil.copyfile(source / "monkey.jungle", dest / "monkey.jungle")
shutil.copyfile(source.parent / "LICENSE-wilayah.txt", dest / "LICENSE-wilayah.txt")
tree.write(dest / "manifest.xml", encoding="utf-8", xml_declaration=True)
print(dest, sorted(selected))
