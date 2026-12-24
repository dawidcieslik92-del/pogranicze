# POGRANICZE • dev/mmo-framework • 24.12.2026

Baza prac sieciowych 7ff49e8, patrz docs/FRAMEWORK_EVALUATION.md. Zachować Nakama i moduł ruchu. Historia wcześniejszych etapów w docs/PROJECT_STATE.md na main. Nie scalać ani nie uruchamiać płatnych procesów bez zgody.

Wzorzec wizualny to wioska Medieval Village MegaKit Quaternius ze zrzutu Dawida. Autorski rynek, ulice i wyjścia w duchu Metin2, kamera izometryczna. Stylized Nature MegaKit i Fantasy Props MegaKit do porównania. Zwierzęta i zwykli przeciwnicy prości, o naturalnych proporcjach. Bohaterowie mogą mieć więcej detali, bez sztywnych limitów geometrii. Kandydaci bez zatwierdzenia lub zakupu obejmują Holotna Forest Animals, Dungeon Mason RPG Monster Bundle Polyart, N-hance RPG Characters oraz Soresa. Dla bohatera sprawdzić też Universal Base Characters z Modular Character Outfits Fantasy i Universal Animation Library.

## Próba animacji

Osobna scena używa czterech modeli kontrolnych Quaternius (CC0). Pochodzenie plików GLB, rewizje i sumy SHA256 w tools/install_cast.py. Rycerz z Animated Knight Pack jest punktem odniesienia. Wilk i koń z Ultimate Animated Animal Pack, nietoperz z https://poly.pizza/m/hNO9XvjlKa. Modele pochodzą z kopii na GitHubie. W repo zapisano instalator, bez binariów. Imp ze sprawdzonego pliku Bestiary nie miał klipów.

```sh
python tools/install_cast.py
godot --headless --import
godot --headless -s tests/cast_lab_test.gd
godot scenes/cast_lab.tscn
```

Klawisze 1–4 przełączają spoczynek, chód, bieg i atak w miejscu. Nietoperz w pierwszych trzech stanach lata. V przełącza przybliżenie i odległość kamery osady. Opcjonalnie po przygotowaniu zasobów z docs/ASSET_VILLAGE_LAB.md uruchomić `godot scenes/cast_lab.tscn -- --village` dla osady Tevy.

Godot 4.8 Linux bez obrazu, projekt z wybranymi zależnościami. Pliki pobrano przez integrację GitHub, sprawdzono lokalny tryb instalatora, import, 90 klatek sceny i ruch kości. 16 prób, 14 unikalnych par model–klip. Brak błędów. Trójkąty według get_faces i kości odpowiednio rycerz 956/42, wilk 1962/51, koń 2182/50, nietoperz 1046/23. Wysokości robocze dotyczą obwiedni przed animacją. Brak pomiaru FPS i wizualnej oceny. Nie testowano połączenia HTTP instalatora ani trybu osady.

Dalej pozyskać darmową część Medieval Village MegaKit, zestawić moduły rynku z modelami w tej samej kamerze, sprawdzić ruch rąk i stóp, materiały i wydajność w renderze. Dopiero po porównaniu wybrać modele. Scena główna bez zmian.
