# Porównanie renderowania Strażnicy — 23.12.2026

**Eksperyment techniczny, nie zaakceptowany ekran gry.** Ten etap porównuje dostępne technologie, nie proponuje zmiany koncepcji świata. Używa tych samych modeli Tevy, Poly Haven i strażnika z wcześniejszych zasobów CC0; bez nowych pakietów płatnych. Zachowano działający backend Nakama oraz dotychczasową scenę gry.

## Rzeczywiste zrzuty Godot (1280×800, zapis JPG pomniejszony)
- [3D](screenshots/comparison-3d.jpg)
- [2.5D](screenshots/comparison-25d.jpg)
- [2.5D po przesunięciu postaci](screenshots/comparison-25d-moved.jpg)

Wariant 3D renderuje całą scenę za każdym razem. Wariant 2.5D przechwytuje jeden render świata do tekstury i wyłącza aktualizację viewportu sceny; osobny przezroczysty viewport renderuje model postaci 3D i cień kontaktowy. Obie sceny używają tej samej kamery ortograficznej i współrzędnych. W tym eksperymencie otoczenie jest wypalane na starcie, nie offline; zachowujemy oba viewporty w pamięci na potrzeby porównania. Drogi, kamienny centralny plac, oświetlenie i rekwizyty korzystają z istniejących tekstur i modeli. Strażnik używa oryginalnego modelu z animacją Idle_02 bez skalowania do gigantycznych rozmiarów i bez problematycznej funkcji wypalania szkieletu.

## Uruchomienie lokalne
Zależności jak w ASSET_VILLAGE_LAB.md (Terrain3D, import Tevy przez instalator).
- `python tools/install_terrain3d.py`
- `npm ci --prefix tools/village_converter`
- `python tools/install_village_assets.py`
- `godot --headless --path . --editor --import`
- `godot --path . --rendering-method gl_compatibility res://scenes/visual_comparison.tscn`
- Tab przełącza tryb, WASD przesuwa aktora po placu.
- Test z dostępnym wyświetlaczem/OpenGL: `godot --path . --rendering-method gl_compatibility --audio-driver Dummy --script tests/visual_comparison_test.gd`.
- Test statyczny: `godot --headless --path . --script tests/village_lab_test.gd`.

## Weryfikacja (wykonana lokalnie)
Godot 4.8, Linux, Xorg dummy + Mesa llvmpipe OpenGL 4.5; brak GPU. 9/9 testów porównania: trzy faktyczne zapisy klatek, zatrzymanie viewportu otoczenia w 2.5D, widoczny prostokąt aktora i cienia 35×42 px z przezroczystym narożnikiem, zgodność pozycji w obu trybach, niezmienność pikseli tła w ruchu, zatrzymanie alternatywnej warstwy po powrocie do 3D. Test 4 budynków, 10 drzew i wymiarów sceny: 0 błędów (przed ostatnią zmianą shaderu; pozycje i wymiary modeli niezmienione). Ostrzeżenie o VSync w sterowniku wirtualnym, bez błędów skryptu. Bez GitHub Actions.

## Decyzja / następny krok
Oba warianty dają zbliżony obraz. Hybryda może ograniczyć liczbę renderowanych elementów świata, ale na razie nie zmierzono FPS/GPU ani rozmiaru mapy w docelowej wersji. Nie ma podstaw do obiecywania przewagi wydajnościowej. Tło jest statyczne, kamera nieruchoma; brak podziału mapy na segmenty, zasłaniania za budynkami, dynamicznych cieni otoczenia, animacji chodu i pełnych kolizji. Ruch testowy ograniczony do środka placu; nie jest to gra MMO. Graficznie osada nadal jest zbyt rzadka i wymaga kompozycji, zagęszczenia rekwizytów, spójnego stylu i lepszej czytelności postaci. Najpierw przygotować następny prototyp 2.5D z przejściem za obiektami, animowanym chodem i testem na sprzęcie z GPU; równolegle zachować wariant 3D jako punkt odniesienia. Dopiero wtedy zdecydować o produkcyjnym rendererze. Nie scalać na main ani nie zmieniać głównej sceny przed akceptacją.
