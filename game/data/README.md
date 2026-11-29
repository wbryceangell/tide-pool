# game/data/

Written by the Content maker. Holds the species and pool rules as data: one `CreatureData` `.tres` per species in `creatures/`, and the one `PoolRules` `.tres` at `pool_rules.tres`. Tests live in `tests/`.

## Reference

- `creatures/goby.tres`: CreatureData, species `goby` (Goby), 4 start, 220 px/s, eats WATER, 20 s hunger, 300 px sense.
- `creatures/hermit_crab.tres`: CreatureData, species `hermit_crab` (Hermit crab), 3 start, 90 px/s, eats FLOOR, 30 s hunger, 200 px sense.
- `creatures/sea_star.tres`: CreatureData, species `sea_star` (Sea star), 2 start, 25 px/s, eats FLOOR, 45 s hunger, 120 px sense.
- `pool_rules.tres`: PoolRules, 90 s run, 10 s wash-in, 5 pellets, 2 s refill, 3 s sink, 10 s rot, 0.6 meal, 0.25 low-hunger flash, 8 px eat reach, palette colours.
- `tests/test_data.gd`: loads every creature file and `Scenes.RULES` and checks them against the GDD.
