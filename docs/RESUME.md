# Plan rozwoju projektu
Założenia: oryginalne MMORPG typu dark fantasy, kamera izometryczna, docelowa wersja Windows. Inspiracja mechanikami Tibia, Broken Ranks, Metin2 i Albion Online, bez kopiowania ich zasobów. Bez płatnych usług na etapie prototypowania. 
1. Pre-Alpha 0.1: lokalny fundament i prototyp walki.
   Pre-Alpha 0.2: nowa oprawa, 9 modeli środowiskowych, 5 modeli postaci, animacje, tekstury, minimapa, ikony i testy 23/23.
   Pre-Alpha 0.3 (obecny stan): chłodniejsza oprawa, 3 zestawy tekstur CC0, zmodyfikowane proporcje, przełączany filtr, testy 29/29.
2. Następny etap: dostrojenie artystyczne po testach użytkownika, rozbudowa animacji i lokacji, dane potworów i przedmiotów w zasobach, testy ścieżek, panel ustawień.
3. Wczesny proof of concept sieci: autorytatywny serwer, klient wysyła intencje, replikacja ruchu, walidacja obrażeń, podłączenie dwóch klientów. Nie przechowywać autorytatywnych decyzji w lokalnym zapisie.
4. Progresja, klasy/specjalizacje, umiejętności, zadania, dalsze lokacje, instancje.
5. Trwałość danych, konta, handel i marketplace — transakcje atomowe, walidacja, historia, zabezpieczenie przed powielaniem.
6. Grupy, dzielone doświadczenie i łup, gildie, terytoria, PvP oraz testy użytkowników.
Nakama SDK, Terrain3D i GUT będą oceniane pod kątem kompatybilności i potrzeb; obecnie silnik wystarcza do prototypu.
GitHub: osobne repozytorium prywatne po udostępnieniu lub utworzeniu, bez mieszania z od.nowa Gabinet; nie uruchamiać płatnych workflow bez osobnej zgody.

## Pre-Alpha 0.4 — bieżący etap
Zrealizowano: cztery modele CC0 z naturalnymi proporcjami, dwa wymienne pancerze, miecz i narzędzia, atlas i trwała eksploracja, timingi walki, blok i unik, seria ciosów, wczesny gathering z fachem i zbytem, 43/43 testy integracyjne. Forward+ domyślnie, do weryfikacji na GPU użytkownika. Następny etap: animacje broni o jakości produkcyjnej, osobne modele stworzeń, widoczne sloty rękawic/hełmów/butów i rzeczywiste dropy wyposażenia, dopracowanie osady, interfejsu i mapy, podstawy danych przedmiotów. Patrz PLAYER_RESEARCH.md.
