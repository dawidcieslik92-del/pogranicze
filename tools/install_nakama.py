#!/usr/bin/env python3
"""Install the official Nakama Godot 4 SDK v3.4.0 (Apache 2.0)."""
import argparse
import hashlib
from pathlib import Path, PurePosixPath
import shutil
import tempfile
import urllib.request
import zipfile

ROOT = Path(__file__).resolve().parents[1]
PREFIX = PurePosixPath('addons/com.heroiclabs.nakama')
URL = 'https://github.com/heroiclabs/nakama-godot/releases/download/v3.4.0/nakama-3.4.0.zip'
SHA256 = '540c7ff3556ef114188b93750626fe93cd5e5d151c5850061eb7a163ba7c6f3e'

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--archive', type=Path)
    args = p.parse_args()
    target = ROOT / PREFIX
    if target.exists():
        raise SystemExit('SDK path exists; refusing overwrite.')
    with tempfile.TemporaryDirectory(dir=ROOT) as temp:
        tmp = Path(temp)
        archive = args.archive or tmp / 'nakama.zip'
        if not args.archive: urllib.request.urlretrieve(URL, archive)
        if hashlib.sha256(archive.read_bytes()).hexdigest() != SHA256:
            raise SystemExit('Nakama SDK archive hash mismatch.')
        with zipfile.ZipFile(archive) as z:
            for member in z.infolist():
                path = PurePosixPath(member.filename)
                if path.parts[:2] != PREFIX.parts or member.is_dir(): continue
                if '..' in path.parts: raise SystemExit('Unsafe archive path.')
                dest = tmp / path
                dest.parent.mkdir(parents=True, exist_ok=True)
                with z.open(member) as source, dest.open('wb') as out:
                    shutil.copyfileobj(source,out)
            (tmp / PREFIX / 'LICENSE').write_bytes(z.read('LICENSE'))
        target.parent.mkdir(exist_ok=True)
        shutil.move(tmp / PREFIX,target)
    print('Official Nakama SDK installed and verified.')

if __name__ == '__main__': main()
