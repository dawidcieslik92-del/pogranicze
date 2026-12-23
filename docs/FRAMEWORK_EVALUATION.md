# Wybór frameworków MMORPG — 2026-12-23

## Decyzja dla POGRANICZA
Nie zmieniamy silnika tylko dlatego, że prototyp ma słabą oprawę. Framework sieciowy sam nie poprawia modeli, animacji ani kierunku artystycznego. Zachowujemy Godot 4.8 i izometrię 3D; wymieniamy słabe elementy na gotowe, zgodne licencyjnie rozwiązania. Osobną gałąź do porównania silnika rozważyć dopiero, gdy istnieje mierzalny blocker technologiczny. Nie kopiować gry Ekonia, WoW ani Tibii.

| Narzędzie | Wniosek |
|---|---|
| Nakama OSS + oficjalny SDK Godot | Wybrane, rzeczywiście uruchomione. Konto, zapis, czat, grupy jako baza gildii; nie zastępuje zasad RPG, autorytatywnej walki, ekonomii. |
| Godot Tiny MMO (MIT code) | Sprawdzono pobrany commit f4ed04f20963c3285117e58b1149fa1117658d3c. Projekt zawiera klasy, zadania dzienne, inventory, guild, NPC, mapy, SQLite, protokół binarny i AOI. Jest eksperymentalny i zbudowany głównie dla 2D; licencja kodu nie oznacza swobodnej redystrybucji całego asset packa. Nie uruchomiono kompletnej gry upstream. Wybrano przenośne komponenty; pierwszy — interpolacja ruchu przeniesiona do 3D i przetestowana. Nie dublować logiki kont i grup Nakama. Kolejne: ocena schematów przedmiotów, dziennych zadań, obszaru widoczności. |
| AnyMMO / AnyRPG / FishNet | Rozwiązanie dla Unity/C#, nie bezpośrednia wtyczka Godot. Potencjalny kandydat na niezależny prototyp Unity tylko w razie uzasadnionego testem problemu silnika; nie potwierdzono kosztów ani wydajności dla POGRANICZA. |
| AzerothCore / TrinityCore / OpenCoreMMO | Emulatory związane z protokołem i danymi konkretnych gier. Nie importować świata, danych, zaprojektowanej zawartości ani klienta. Łączenie z naszym klientem i autorskim światem wymagałoby przepisywania integracji. Nie wybrane. |
| Colyseus | Kandydat uniwersalny JS/TS, ale nie instalować równoległego backendu bez potrzeb. Nakama ma już sprawdzony SDK i działające integracje. |

Źródła: https://github.com/SlayHorizon/godot-tiny-mmo, https://github.com/heroiclabs/nakama, https://github.com/heroiclabs/nakama-godot, https://www.anymmo.org/, https://github.com/AnyRPG/anymmo-fishnet, https://github.com/azerothcore/azerothcore-wotlk. Dla Godot: https://heroiclabs.com/docs/nakama/client-libraries/godot/.

## Uruchomienie lokalnego prototypu
`python tools/install_nakama.py` instaluje oficjalny SDK Godot 4 (v3.4.0, SHA256, Apache 2.0), zachowuje licencję. `godot --headless --editor --import --path .`.

Z Docker Compose lokalnie: `docker compose -f backend/compose.yaml up -d`. W repo znajdują się lokalne przykładowe dane dostępowe, nie sekrety produkcyjne. API dostępne wyłącznie na loopback; przed produkcją zmienić klucze, wdrożyć TLS, bezpieczne logowanie, weryfikację, konfigurację i audyt. Bez płatnej chmury. Compose nie uruchomiono (brak Dockera); poniższe testy wykonano na natywnych binariach.

`godot --headless --path . --script tests/nakama_online_test.gd` oraz `godot --headless --path . --script tests/remote_motion_test.gd`.

## Faktyczny wynik
Linux, Godot 4.8, Nakama 3.43.1, PostgreSQL 17.12. Natywne release binaries, baza na 127.0.0.1, 20 migracji Nakama zastosowanych, rzeczywiste żądania Godot SDK do serwera i dwa oddzielne konta testowe. 21/21: limit czterech slotów, tworzenie postaci od poziomu 1, odmowa nadpisania i niepoprawnych danych, próba manipulacji złotem/poziomem, izolacja kont i niedostępność surowego obiektu storage, ponowne logowanie/odczyt, dwa ws, wspólne pomieszczenie czatu z faktycznym dostarczeniem wiadomości, grupa społecznościowa i dołączenie drugiego konta, serwerowy match 10 Hz z dwiema postaciami oraz odbiór migawki przez drugą osobę po odrzuceniu sfałszowanych współrzędnych i ograniczeniu prędkości. 5/5 testów adaptacji interpolacji Tiny MMO do 3D. Serwer po testach zatrzymany. Bez nowego CI. Licencje: Nakama i SDK Apache 2.0, komponent Tiny MMO MIT (third_party/godot-tiny-mmo/LICENSE). Nie importowano upstreamowych grafik, map ani treści.

## Granice prototypu
Test logowania urządzeniem, nie docelowe konta e-mail/hasło. Nazwy roboczo ASCII, nie ma globalnej unikalności. Nie ma jeszcze pełnej sesji aktywnej jednej postaci, ochrony przed botami, autorytatywnej walki, kolizji, pełnego routingu kanałów, UI czatu/gildii ani synchronizacji migawki ruchu z dotychczasową sceną. Prototyp matcha dopuszcza do 20 graczy, jedną sesję konta w danej instancji; nie egzekwuje tego jeszcze globalnie. RPC tworzący testowy świat i testowe dane logowania muszą zostać usunięte przed wdrożeniem produkcyjnym. Grupy są działającym mechanizmem backendowym, nie ukończonymi gildiami RPG. Interpolator jest gotowym komponentem klienta, jeszcze bez połączenia z replikacją. Brak benchmarku na tysiącach graczy. Brak nowego renderu Godot; scena dev/asset-village nadal wymaga weryfikacji graficznej. Następny etap: włączenie autorytatywnej instancji oraz interpolacji do nowej sceny, wybór spójnych gotowych modeli i animacji, rzeczywista ocena ekranu rozgrywki. Nie wprowadzaj kolejnej makiety jako finalnej oprawy.

Match: `backend/modules/frontier_world.lua`. Serwer sam tworzy pozycję startową, przyjmuje kierunek x/z i rosnący numer sekwencyjny, ogranicza wektor i ruch do 4 m/s na mapie 60×60 m, wygasza stare wejścia, rozsyła stan 10 razy/s. To jeszcze nie docelowy system walki ani nawigacji. Lokalny test dwóch klientów przesłał próbę ruchu z dx=100 oraz bezwzględnym x/z=99999; druga osoba otrzymała dopuszczalną pozycję (bez teleportu). 
