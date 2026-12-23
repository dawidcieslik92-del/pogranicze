# Wariant osady z gotowych zasobów — 2026-12-23

Gałąź izolowana od dotychczasowego świata. Nie jest gotową grą, nie podmieniono sceny głównej. Zamiast domów z pudeł i małych saplingów: gotowe modele gospody, kuźni, domów i dojrzałych sosen, bez skalowania do przypadkowych wymiarów. Oryginalny układ w skali metrycznej. Kamera ortograficzna z góry.

## Odtwarzalne przygotowanie (bez CI)
W katalogu projektu, Python 3 i Node.js z npm:

```sh
python tools/install_terrain3d.py
cd tools/village_converter
npm ci
cd ../..
python tools/install_village_assets.py
godot --headless --editor --import --path .
godot --headless --path . --script tests/terrain3d_probe.gd
godot --headless --path . --script tests/village_lab_test.gd
godot --path . scenes/village_lab.tscn
```

W Windows `godot` oznacza ścieżkę do Godot 4.8. Model loader przetwarza gotowe GLB za pomocą glTF Transform oraz Meshoptimizer, ponieważ Godot 4.8 nie importuje bezpośrednio EXT_meshopt_compression / KHR_mesh_quantization. Wersje i SHA256 są przypięte. Nie usuwać KTX2 (Godot importuje po zdjęciu kompresji geometrii). Nie śledzimy pobieranych i konwertowanych modeli ani dodatku w Git; instalatory odtwarzają zasoby. Nie nadpisują innej wersji. Licencje zachować w dystrybucji.

## Źródła
- Terrain3D 1.1.0-stable (MIT), https://github.com/TokisanGames/Terrain3D/releases/tag/v1.1.0-stable; oryginalny plik LICENSE.txt pozostaje w addons/terrain_3d.
- Tevy, CC0 1.0, https://tevy.dev/models/medieval-tavern, https://tevy.dev/models/blacksmith-forge, https://tevy.dev/models/timber-frame-house, https://tevy.dev/models/scots-pine. Wersja v1, sosna LOD1, pozostałe LOD0. Zmiana: dekompresja i dekwantyzacja geometrii, zachowana skala i materiał.
- glTF Transform 4.5.1 (MIT) i Meshoptimizer 0.25.0 (MIT), lockfile w tools/village_converter.
- Tekstury ziemi z istniejącego projektu (Poly Haven CC0, patrz ASSETS.md).

## Testy faktyczne
Godot 4.8 lokalnie, Linux headless: Terrain3D 6/6 (próbki wysokości i dwa załadowane materiały). Scena osady: 4 budynki, 10 sosen, brak przecinających się obwiedni budynków, zachowane wymiary, posadowienie i ortografia; 0 błędów testu. Import po konwersji bez błędów. Bez uruchamiania GitHub Actions w tym etapie.

Brak testu renderowania: środowisko nie umożliwiło uruchomienia serwera obrazu X11. Nie oceniono estetyki, FPS, GPU Windows, kolizji, nawigacji, ruchu i integracji NPC. Wysokości w obrębie 66 m utrzymano płaskie z myślą o istniejącej logice ruchu; wzgórza na obrzeżach nie są jeszcze obszarem gry. Scena główna na bazowym commicie ma regresję: bake_mesh_from_current_skeleton_pose wywołane przed rejestracją skina, smoke.gd oczekuje AnimationPlayer, a kod zapisuje bool. Nie twierdzimy, że testy starej gry przeszły. Po weryfikacji prawdziwego renderu przenieść gotową geometrię na funkcjonalne mapy i dopiero podpiąć NPC, kolizje i ruch.
