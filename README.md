# Pogranicze: Szczeliny Otchłani — Pre-Alpha 0.4

Oryginalny lokalny prototyp gry izometrycznej dark fantasy, fundament przyszłej gry online. Rozwinięcie projektu 0.3 — nie zaczynamy od nowa.

## Uruchomienie na Windows
1. Rozpakuj cały ZIP w osobnym folderze, pozostaw wcześniejszą wersję jako backup.
2. W Godot 4.8 wybierz Import i wskaż project.godot. Przy pierwszym imporcie poczekaj na zasoby.
3. Uruchom F5. Domyślny renderer Forward+ (Vulkan), MSAA 2×, efekty oświetlenia i cieni. W razie problemu z GPU ustaw renderer Compatibility w prawym górnym rogu edytora. Nie sprawdzono renderowania na GPU Windows.
4. Projekt zachowuje nazwę i format poprzedniego zapisu, rozszerza go o mapę, zbroję i fach. Zachowaj kopię wcześniejszego zapisu.

## Sterowanie
| Klawisz | Działanie |
| --- | --- |
| WASD / strzałki / lewy klik terenu | ruch |
| Lewy klik potwora / Tab | wybór celu, podejście i automatyczny atak |
| 1 | podstawowy cios, seria trzech uderzeń |
| 2 | atak obszarowy (mana, czas odnowienia) |
| 3 | mikstura |
| 4 | blok (stamina, 0,75 s) |
| Spacja | unik w kierunku ruchu lub wstecz |
| E | interakcja / rozpoczęcie zbioru; ruch przerywa zbiór |
| I | wyposażenie, handel i ulepszanie przy NPC, założenie pancerza |
| M | atlas aktualnie zbudowanego regionu; klik ustawia znacznik, nie automatyczną trasę |
| Kółko myszy | przybliżenie |
| F5 w grze | zapis lokalny |
| F6 w grze | przełącz filtr koloru |
| Esc | zamknij okna, anuluj cel lub zbieranie |

## Co zmieniono
- Minimapa śledzi gracza; odkrywanie terenu, zapis mgły, duży atlas regionu.
- Cztery nowe modele o naturalnych proporcjach. Bohater ma dwa wymienne pancerze. Pierwsze ulepszenie miecza odblokowuje pancerz płytowy, który zmniejsza otrzymywane obrażenia o 20%. Miecz zmienia rozmiar i kolor wraz z ulepszeniem.
- Walka z fazą przygotowania i momentem trafienia, sygnalizowane ataki potworów, unik, blok, seria ciosów, pasek celu, rozbłysk, cząstki, dźwięki.
- Zbieranie rudy i drewna 3 sekundy, progres, narzędzie, efekt uderzenia i dźwięk, przerwanie przez ruch lub obrażenia, fach zwiększający uzysk co piąty zbiór; sprzedaż surowców u kupca.
- Zapis lokalny, odradzanie, dotychczasowe XP, poziomy, łupy, kowal i sklep działają.

## Ograniczenia
To nadal pre-alpha offline: jeden mały region, siedmiu przeciwników; przeciwnicy używają modeli humanoidalnych, nie indywidualnie projektowanych potworów. Ruch i ataki nowych modeli są częściowo proceduralne, nie profesjonalnie przechwyconym kompletem walki. Nie ma jeszcze pełnego systemu slotów EQ, klas, osobnych instancji dungeonów, gildii, marketplace, PvP ani serwera. Nie testowano renderowania Forward+ na realnym GPU, wyłącznie import i logikę w trybie headless. Brak gotowego exe; uruchamianie w Godot. Zapis jest lokalny i nieodporny na oszustwa.

## Testy
Godot 4.8:
- godot --headless --path . --editor --import --quit
- godot --headless --path . --quit-after 180
- godot --headless --path . --script res://tests/smoke.gd

43/43 testy integracyjne (świeży profil danych). Szczegóły: docs/TESTS.txt.
Licencje: docs/ASSETS.md. Badanie opinii graczy, wnioski, UX: docs/PLAYER_RESEARCH.md. Plan dalszych prac: docs/RESUME.md.
