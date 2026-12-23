# Zasoby
Wszystkie modele świata i postaci obecnej wersji powstają proceduralnie z oryginalnego kodu projektu.

## Tekstury z Poly Haven (CC0)
- ground.jpg — Rocky Terrain 02, https://polyhaven.com/a/rocky_terrain_02
  1K JPG diffuse, MD5 cf604d3868398a6a996cb5ba330dd3ab
- wall.jpg — Castle Wall Slates, https://polyhaven.com/a/castle_wall_slates
  1K JPG diffuse, MD5 0f32f47b63c6303ba0d2c79d6672a402
- wood.jpg — Wood Planks Grey, https://polyhaven.com/a/wood_planks_grey
  1K JPG diffuse, MD5 f2b4a70fed329c13850917c5f2d1498c

Licencja: https://polyhaven.com/license — CC0 1.0.
Pliki pobrano z adresów zwróconych przez API Poly Haven; sumy kontrolne zgodne.
Silnik Godot: https://godotengine.org/license — MIT. Do dystrybucji pliku wykonywalnego dołączyć informacje licencyjne silnika i zależności.

Na tym etapie nie zainstalowano zewnętrznych dodatków do Godot. Kenney i Quaternius pozostają kandydatami na kolejne etapy, nie zawarte w projekcie.

## Pre-Alpha 0.2 — zasoby zewnętrzne
Poly Haven (CC0, https://polyhaven.com/license), pobrane z oficjalnego API, sumy MD5 plików źródłowych sprawdzone. Modele przekonwertowano do GLB w Blenderze; wybrane siatki poddano redukcji geometrii.
- https://polyhaven.com/a/pine_sapling_small
- https://polyhaven.com/a/fern_02
- https://polyhaven.com/a/shrub_02
- https://polyhaven.com/a/grass_medium_01
- https://polyhaven.com/a/rock_moss_set_01
- https://polyhaven.com/a/dead_tree_trunk_02
- https://polyhaven.com/a/wooden_crate_01
- https://polyhaven.com/a/wooden_barrels_01
- https://polyhaven.com/a/large_castle_door

Nowe tekstury diffuse i normal mapy 1K:
- https://polyhaven.com/a/forest_floor
- https://polyhaven.com/a/cobblestone_floor_04
- https://polyhaven.com/a/clay_roof_tiles_02
- https://polyhaven.com/a/grass_path_2

Postacie i animacje KayKit, Kay Lousberg, licencja CC0, pliki licencji w assets/kaykit:
- Adventurers: Knight, Barbarian i Rogue Hooded, https://github.com/KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0 (commit 672074b73ba276876a19e8816ecdc5241817ab47).
- Skeletons: Skeleton Minion i Skeleton Warrior, https://github.com/KayKit-Game-Assets/KayKit-Character-Pack-Skeletons-1.0.

Ikony — Game-icons.net, CC BY 3.0, https://creativecommons.org/licenses/by/3.0/:
- Lorc: broadsword, crossed-swords, crystal-cluster, knapsack, potion-ball, spinning-sword, stone-block, wolf-head.
- Delapouite: wood-pile.
- Źródło: https://github.com/game-icons/icons ; atrybucja w panelu wyposażenia. Ikony niezmodyfikowane.

Żaden zasób nie pochodzi z czterech gier będących inspiracjami projektu.

## Pre-Alpha 0.3 — ciemniejsza oprawa
Nowe tekstury 1K diffuse oraz normal mapy pobrane z oficjalnego API Poly Haven i sprawdzone z sumami MD5 (CC0):
- https://polyhaven.com/a/grass_ground — dark_grass
- https://polyhaven.com/a/mossy_cobblestone — dark_paving
- https://polyhaven.com/a/stony_dirt_path — dark_path
Własny shader wody, filtr koloru, modyfikator proporcji istniejącego szkieletu postaci oraz materiały nie zmieniają źródłowych modeli i zachowują animacje KayKit.

## Pre-Alpha 0.4
Cztery modele 3D z vibeassets (publikowane jako CC0, wygenerowane i zriggowane przez autorów zasobów w Meshy; nie pochodzą z wymienionych gier):
- guard.glb: https://vibeassets.io/a/9h7odik5fl — strażnik, animacja bazowa Idle_02.
- under.glb: https://vibeassets.io/a/bgvqztpyki — przeszywanica.
- plate.glb: https://vibeassets.io/a/lvj49vzlzd — pełna zbroja gotycka.
- inquisitor.glb: https://vibeassets.io/a/k6bdm27lba — zakapturzona postać.
Modyfikacje: skalowanie do wymiarów sceny, ciemniejsze materiały, przypięcie własnych proceduralnych broni i narzędzi do szkieletu, transfer rotacji klipu Idle_02 na modele pancerzy, nowy modyfikator ruchu i walki. Własne geometrie oraz syntetyczne, proceduralnie wygenerowane dźwięki uderzeń w assets/audio.
