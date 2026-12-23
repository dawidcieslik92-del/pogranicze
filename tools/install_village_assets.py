#!/usr/bin/env python3
"""Install pinned free CC0 Tevy village GLBs, preserving original scale."""
import hashlib
from pathlib import Path
import tempfile
import subprocess
import shutil
import urllib.request

ROOT = Path(__file__).resolve().parents[1]
CONVERTER = ROOT / "tools/village_converter/convert.mjs"
ASSETS = {
    'blacksmith-forge': (0, 'a2d0b78903c77bdb13cf61713847e01160ff28fa0a00d1b3fb1cd90de960bbf5'),
    'medieval-tavern': (0, 'eacbbf1f97fcd8111c21b5fca435f688729f4ae4ecedb7d625a4d8c7d3e01b67'),
    'scots-pine': (1, '9b6b04bd8c42f94abb5f6553106642eec808439ae2309846583b915c9b1c8d90'),
    'timber-frame-house': (0, '0e78b4bda58e2cf55c8539ba32678c03f4c8115ce40fc00073db12afed2a53c1'),
}

OUTPUTS = {
    'blacksmith-forge': 'f3d172657fc03f3d7ad6d29d79f6d0cbdbceef6880b26d3308831219e76b270a',
    'medieval-tavern': 'afaee8e86baee4d16f165b22eba2549fdd4eb949f8581cab0a2d9c2f01b7c838',
    'scots-pine': 'b3f52b8363f463c9f68ac74e9e704d2f7f73a06dbe888886a6350e1c64885dfd',
    'timber-frame-house': '4c5c354b64657e2c8d2dce12b65c9d1a9157034575e7096e4588e1914bc826f5',
}

def main():
    if not (CONVERTER.parent / 'node_modules').is_dir():
        raise SystemExit('Run npm ci in tools/village_converter first.')
    if not shutil.which('node'):
        raise SystemExit('Node.js required for GLB conversion.')
    folder = ROOT / 'assets/village'
    folder.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=folder) as temp:
        for name, (lod, digest) in ASSETS.items():
            target = folder / f'{name}.glb'
            if target.is_file():
                if hashlib.sha256(target.read_bytes()).hexdigest() != OUTPUTS[name]:
                    raise SystemExit(f'Existing {target} differs; refusing overwrite.')
                print(f'{name}: already verified')
                continue
            downloaded = Path(temp) / target.name
            urllib.request.urlretrieve(f'https://tevy.dev/models/{name}/v1/lod{lod}.glb', downloaded)
            if hashlib.sha256(downloaded.read_bytes()).hexdigest() != digest:
                raise SystemExit(f'{name}: integrity check failed')
            converted = Path(temp) / ('converted-' + target.name)
            subprocess.run(['node', str(CONVERTER), str(downloaded), str(converted)], check=True)
            if hashlib.sha256(converted.read_bytes()).hexdigest() != OUTPUTS[name]:
                raise SystemExit(f'{name}: converted GLB hash mismatch')
            converted.replace(target)
            print(f'{name}: installed and verified')

if __name__ == '__main__':
    main()
