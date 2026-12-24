"""Fetch only the four CC0 model files from pinned mirrors, never project code."""
from hashlib import sha256
from pathlib import Path
from urllib.request import urlopen

DEST = Path(__file__).resolve().parents[1] / "assets/probe"
ROOT = "https://raw.githubusercontent.com/"
PACK = ROOT + "g0ddest/renethack/9bde1b91693183640c6c5fecf904df451240a2c8/client/godot/art/cc0/quaternius/"
MODELS = {
    "Knight": (ROOT + "160701541-cell/xinyanshuo/375d435db0cf618ea0bb332b5f7bf513051a90fc/game-source/godot3d/assets/free_cc0/quaternius_knight/public/models/knight.glb",
               "71d710f21e01566e4c4d8fb3e2f06af9222f62132a01455855fd9353ee54a685"),
    "Wolf": (PACK + "animals/Wolf.glb", "16ac96339d06f7def9af20d5d9b27622d61e53580dab43970c9edb1bffbe8f84"),
    "Horse": (PACK + "animals/Horse.glb", "fae7a7ec91e0d6a33554efb896fac9c4e8c632644183bcb8cc962f673d3ce609"),
    "Bat": (PACK + "monsters/Bat.glb", "ff20d0c0d68be4ed4ba3a402b8ceaeaf54de5d0c9dc3968117749214aee63c9b"),
}

def install():
    DEST.mkdir(parents=True, exist_ok=True)
    for name, (url, digest) in MODELS.items():
        path = DEST / (name + ".glb")
        existing = path.exists()
        if existing:
            data = path.read_bytes()
        else:
            with urlopen(url, timeout=60) as response:
                data = response.read(2_000_000)
        if sha256(data).hexdigest() != digest:
            raise ValueError(f"Unexpected SHA256 for {path}, refusing to write")
        if not existing:
            with path.open("xb") as output:
                output.write(data)
        print(name, "OK")

if __name__ == "__main__":
    install()
