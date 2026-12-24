"""Install CC0 Quaternius Medieval Village MegaKit (Standard subset)."""
from hashlib import sha256
from pathlib import Path
from urllib.request import urlopen

HERE = Path(__file__).resolve().parent
DEST = HERE.parent / "assets/market"
BASE = "https://raw.githubusercontent.com/J-Ponzo/gltf-medieval-village-megakit/21104b4045261c28fc312360841ed1a7b0ac8782/glTF/"


def install():
    DEST.mkdir(parents=True, exist_ok=True)
    records = (HERE / "market.sha256").read_text().splitlines()
    # Install glTF descriptors last so editor imports see all dependencies.
    for record in sorted(records, key=lambda row: row.endswith(".gltf")):
        digest, name = record.split()
        path = DEST / name
        existing = path.exists()
        if existing:
            data = path.read_bytes()
        else:
            with urlopen(BASE + name, timeout=90) as response:
                data = response.read(16 * 1024 * 1024)
        if sha256(data).hexdigest() != digest:
            raise ValueError(f"Unexpected content for {name}, refusing to write")
        if not existing:
            with path.open("xb") as output:
                output.write(data)
    print(f"Verified {len(records)} market files")


if __name__ == "__main__":
    install()
