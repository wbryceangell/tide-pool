task: TP-01 The three species and the pool's rules as data   maker: content   folders: game/data/
reads: design/gdd.md ("Creatures", "Food", "Tide and run length", "Art and audio"), agents/conventions.md, game/contracts/
needs: main
done when: `game/data/creatures/` holds one `CreatureData` .tres per species in the GDD's "Creatures" table (goby, hermit crab, sea star) with its start count, speed, feeds, hunger seconds, and sense radius from the table, and the spawn, body, and colour values in Notes; `game/data/pool_rules.tres` is a `PoolRules` with the GDD's run length, wash-in time, pellet max, refill, sink and rot times, meal share, low-hunger flash share, and the palette colours; GUT tests in `game/data/tests/` load every .tres in `Scenes.CREATURE_DIR` and check each against the GDD's numbers by its fields (exactly one species feeds from water, start counts sum to 9, the slowest species has the longest hunger), and load `Scenes.RULES` and check its numbers; `game/data/README.md`'s Reference lists the files; a full `tools/check.sh` ends `check: PASS`.
size: S
model: haiku   effort: low

## Notes

Values the GDD leaves to the data (pool pixels, 1280 x 720; the pool's floor rocks sit around (480, 260) and (820, 440), and its walls are 40 px wide):

| Species | body | body_radius | blocked_by_rocks | spawn_center | spawn_spread | color |
|---|---|---|---|---|---|---|
| goby | FISH | 10 | false | (640, 300) | 150 | `f2c14e` |
| hermit_crab | CRAB | 16 | true | (280, 520) | 70 | `e0603a` |
| sea_star | STAR | 18 | true | (1040, 560) | 50 | `c74b8b` |

Species ids are `goby`, `hermit_crab`, `sea_star`; display names "Goby", "Hermit crab", "Sea star". `eat_reach` stays at its default.
