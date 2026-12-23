# POGRANICZE — instancje i gospodarka
Stan: specyfikacja, 2026-12-23. Nie jest to wdrożenie gry.
## Reguły obowiązujące
- Prywatne dungeony PvE, rajdy PvE i współdzielone Rozdarcia PvPvE przenoszą graczy na osobne mapy.
- Wariant instancji określa minimalną, zalecaną i maksymalną liczebność oraz stałe statystyki przeciwników. Faktyczna liczebność, śmierć, rozłączenie i opuszczenie drużyny nie zmieniają parametrów ani tabeli łupów. Niepełna drużyna akceptuje ostrzeżenie.
- Wspólne modele, animacje i tekstury; trudność zmienia statystyki, zachowania i fazy walki.
- Rozdarcia: niestabilne solo; nasycone 1–3; głębokie, pradawne i pierwotne 2–5. Tryb otwarty dopuszcza wszystkie dozwolone liczebności. Tryb ograniczony: solo, 2–3 lub 4–5 w granicach danego wariantu; dla nasyconych i głębokich. Pradawne i pierwotne otwarte (propozycja). Ostrzeżenie o przewadze liczebnej.
- Klucze i wejściówki z zadań, łupów, rzemiosła i handlu; zużycie przy rozpoczęciu instancji. Jedna wejściówka na drużynę (propozycja).
- Skrzynie, przenośne szkatułki, osobne tabele łupów elit i bossów; ekskluzywne nagrody trudnych wariantów. Handel surowcami, wyposażeniem, wejściówkami i szkatułkami.
- Wędkarstwo: rybak, sprzęt, przynęty, zezwolenia, ryby do żywności i rzadkie znaleziska do ulepszeń. Górnictwo i inne profesje zasilają receptury.
- Ulepszanie: jawne szanse sukcesu i skutków porażki; zwykły kowal nie zawsze niszczy przedmiot. Rzadkie zabezpieczenia z bossów, rajdów i rzemiosła. +12, grawerowanie, jakość, klejnoty i przebudzenie są propozycjami do balansowania.
- Autorskie nazwy, grafiki i adaptacje mechanik; bez kopiowania innych gier.
## Testy akceptacyjne
1. Wariant pięcioosobowy z 3 i 5 graczami daje identyczne statystyki i tabelę łupów.
2. Rozłączenie lub śmierć nie osłabia przeciwnika.
3. Nieprawidłowa liczebność blokuje wejście; niepełna drużyna wymaga akceptacji.
4. Rozdarcie ma stałe statystyki dla wszystkich drużyn; ograniczony matchmaking nie miesza niedozwolonych liczebności.
5. Ponowne połączenie nie duplikuje nagród ani wejściówek.
## Następny etap
Odnaleźć źródła Godot (main obecnie zawiera katalog docs), zaimplementować konfigurację instancji i testy, następnie zintegrować z mapami, walką i serwerem. Mnożniki wymagają testów balansu. Nie uruchamiać płatnego CI bez potrzeby.
