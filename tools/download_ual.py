#!/usr/bin/env python3
"""Download the original free Quaternius GLB, verified against the mirror hash.
The compact runtime donor is already in the repository; this is only for rebuilding it.
"""
import hashlib
from pathlib import Path
import tempfile
import urllib.request

URL = "https://github.com/WaviestSun/atelier-packs/releases/download/characters-1/UAL1_Standard.glb"
SHA = "69591853d817488edaa8fd9bf8fc1d821eaeaf789f8627b3cd23b41c4ed67997"
DEST = Path(__file__).resolve().parents[1] / "assets/animation/UAL1_Standard.glb"

def main():
    DEST.parent.mkdir(parents=True, exist_ok=True)
    if DEST.exists():
        if hashlib.sha256(DEST.read_bytes()).hexdigest() != SHA:
            raise SystemExit("Existing asset has unexpected hash; refusing overwrite.")
        print("Already verified.")
        return
    with tempfile.TemporaryDirectory(dir=DEST.parent) as temp:
        path = Path(temp) / DEST.name
        urllib.request.urlretrieve(URL, path)
        if hashlib.sha256(path.read_bytes()).hexdigest() != SHA:
            raise SystemExit("SHA-256 mismatch; refusing installation.")
        path.replace(DEST)
        print("Verified source:", DEST)

if __name__ == "__main__":
    main()
