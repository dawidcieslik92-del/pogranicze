# Ocena bibliotek — 2026-12-23
Projekt deklaruje Godot 4.8 Forward Plus. Przed każdą większą mechaniką sprawdzać istniejące rozwiązania, licencje, zgłoszenia błędów i kompatybilność. Nie kopiować zasobów bez licencji.
## Zweryfikowani kandydaci
- Terrain3D 1.1.0: MIT, deklarowane Godot 4.5–4.8+, Windows. https://github.com/TokisanGames/Terrain3D/releases/tag/v1.1.0-stable — kandydat do osobnej sceny testowej terenu, nie zastępować działającej mapy bez porównania FPS, RAM, VRAM, rozmiaru eksportu i kolizji.
- LimboAI 1.9.x: MIT, deklarowane Godot 4.8+, GDScript. https://github.com/limbonaut/limboai — kandydat do AI bossów i NPC, test stanów patrol/pościg/powrót/atak, koszt wielu agentów, autorytatywność serwera.
## Bramki integracji
Przypiąć wersję i sumę kontrolną, zachować licencje i autorstwo, sprawdzić zależności oraz zgłoszenia błędów, testować na osobnej gałęzi, porównać z bazą, zapewnić rollback. GUT i Nakama pozostają do oceny. Nie uruchomiono silnika, nie zainstalowano dodatków, nie wykonano benchmarków ani płatnego CI.
