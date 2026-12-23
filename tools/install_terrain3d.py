#!/usr/bin/env python3
"""Install the exact, verified Terrain3D release into this Godot project."""
import argparse
import hashlib
from pathlib import Path, PurePosixPath
import shutil
import tempfile
import urllib.request
import zipfile

ROOT = Path(__file__).resolve().parents[1]
URL = 'https://github.com/TokisanGames/Terrain3D/releases/download/v1.1.0-stable/Terrain3D_v1.1.0-stable.zip'
SHA256 = '51b78bc758f5759cbc8eaaab14e5cf4e8661717e265fdd760f5abf945f15b243'
PREFIX = PurePosixPath('addons/terrain_3d')


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--archive', type=Path, help='Use a previously downloaded official ZIP')
    args = p.parse_args()
    target = ROOT / PREFIX
    if target.exists():
        raise SystemExit(f'{target} already exists; move it away before installing (no overwrite).')
    with tempfile.TemporaryDirectory(dir=ROOT) as temp:
        tmp = Path(temp)
        archive = args.archive or tmp / 'terrain.zip'
        if not args.archive:
            urllib.request.urlretrieve(URL, archive)
        if hashlib.sha256(archive.read_bytes()).hexdigest() != SHA256:
            raise SystemExit('SHA256 mismatch: refusing installation.')
        with zipfile.ZipFile(archive) as zip_file:
            for member in zip_file.infolist():
                path = PurePosixPath(member.filename)
                if path.parts[:2] != PREFIX.parts or member.is_dir():
                    continue
                if '..' in path.parts:
                    raise SystemExit('Unsafe archive path')
                dest = tmp / path
                dest.parent.mkdir(parents=True, exist_ok=True)
                with zip_file.open(member) as src, dest.open('wb') as out:
                    shutil.copyfileobj(src, out)
        if not (tmp / PREFIX / 'terrain.gdextension').is_file():
            raise SystemExit('Archive does not contain expected extension.')
        target.parent.mkdir(exist_ok=True)
        shutil.move(tmp / PREFIX, target)
    print('Terrain3D 1.1.0-stable verified and installed. Run Godot editor import.')


if __name__ == '__main__':
    main()
