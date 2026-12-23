# Gotowe animacje zamiast tworzenia ich od zera — 23.12.2026

## Wykorzystane i sprawdzone
- KayKit Character Pack Adventures (CC0), już obecny w repo `assets/kaykit/Knight.glb`, licencja `assets/kaykit/LICENSE_adventurers.txt`. Posiada 76 klipów, m.in. ruch, ataki, blok, unik, zbieranie, interakcje i czary. W tym etapie faktycznie użyto Idle, Walking_A i Running_A.
- Godot `RetargetModifier3D` wykonuje transfer rotacji z istniejącego szkieletu na strażnika. Własny kod `scripts/guard_locomotion.gd` dopasowuje nazwy 18 kości, zachowuje skalę i długości kości modelu docelowego, usuwa renderowaną geometrię dawcy i kopiuje tylko wybrane klipy. Nie używa ręcznie tworzonej animacji ruchu ani wypalania siatki.
- Model i tekstury strażnika pozostają bez zmian, nie wyświetlamy kreskówkowego Knighta. Działa w osobnym porównaniu 3D/2.5D; ruch WASD używa Walking_A, stanie Idle. Running_A sprawdzono w testach, jeszcze nie ma przycisku biegu.

## Weryfikacja rzeczywista
Godot 4.8, 8/8 testów retargetingu (klipy, ukrycie dawcy, zmiana rotacji, zachowanie długości/pozycji i skali kości, przejścia stanów). 9/9 testów istniejącego porównania renderingu. Dwie rzeczywiste klatki chodu z bliska porównano pikselowo i obejrzano: [A](screenshots/guard-walk-a.png), [B](screenshots/guard-walk-b.png). Nie wykazały gigantycznych stóp. Chód nadal jest stylizowany i wymaga testu kontaktu stóp z gruntem; nie uznawać za finalną animację wojownika. Zasłanianie postaci w 2.5D pozostaje do rozwiązania. Bez nowych płatnych procesów.

Testy: `godot --headless --path . --script tests/guard_locomotion_test.gd`; `godot --path . --rendering-method gl_compatibility --audio-driver Dummy --script tests/guard_render_test.gd` (wymaga wyświetlacza i katalogu visual-output); istniejący `tests/visual_comparison_test.gd`.

## Dalsze gotowe rozwiązania
- Quaternius Universal Animation Library: część standardowa darmowa CC0, komplet 120+ i część wariantów płatne. https://quaternius.com/packs/universalanimationlibrary.html
- KinemIQ Free Game Animations: publiczna paczka 35 klipów CC0 na bazie Quaternius. https://github.com/Kinemiq/free-game-animations . Pobranie listy release przez API zwróciło 403, nie zainstalowano paczki. Nie deklarować integracji.
- Retargeting w Godot: https://docs.godotengine.org/en/stable/classes/class_retargetmodifier3d.html ; https://docs.godotengine.org/en/4.8/tutorials/assets_pipeline/retargeting_3d_skeletons.html
- NavigationAgent3D i NavigationMesh: gotowe rozwiązanie wyszukiwania ścieżek i unikania przeszkód; użyć zamiast pisać własny A*. https://docs.godotengine.org/en/stable/classes/class_navigationagent3d.html . Nie zintegrowano na tym etapie.
- Przy 3D zasłanianie wynika z bufora głębokości silnika. Przy statycznym tle 2.5D potrzebny jest jeszcze system warstw/masek głębokości; nie znaleziono sprawdzonego gotowego dodatku pasującego do tego konkretnego pipeline'u. Nie wymuszać 2.5D, jeżeli zwiększy zakres pracy.
