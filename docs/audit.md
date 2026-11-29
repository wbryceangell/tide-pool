# Pipeline audit and cost analysis

Batch 1 ran as workflow `wf_9cf39a7c-3bf` on 2026-11-29 (UTC). It merged 4 of 4 cards and ended with `main` at `c67eeb0`.

## What is measured, and where it comes from

| Measure | Source |
|---|---|
| Tokens and dollar cost per agent, per card, per role | `agents/logs/budget-log.csv`, summed from the agents' transcripts by `tools/process/cost_tally.js` at published API rates |
| Wall-clock time per card and per batch | The same rows' first and last transcript timestamps |
| Audit trail: card → branch → commit → merge checks | Each agent's structured result, and `git log` on `main` |
| Retries and failed checks | `check_runs` and `checks` in each maker's result; `first_run_passed` and `not_merged` in each merge |
| Human time | Logged by hand: the GDD brainstorm and the final review |

## Cost by agent

| Agent | Model / effort | Turns | Total tokens | Cost (USD) |
|---|---|---|---|---|
| TP-01 species and pool rules | haiku-5.5 / low | 10 | 258,674 | 0.01 |
| TP-02 creatures | sonnet-5.5 / medium | 9 | 244,753 | 0.27 |
| TP-03 HUD and results | sonnet-5.5 / medium | 11 | 337,792 | 0.31 |
| Integrator, merge 1 | opus-5.5 / medium | 6 | 79,550 | 0.11 |
| TP-04 pool | sonnet-5.5 / medium | 11 | 364,991 | 0.36 |
| Integrator, merge 2 | opus-5.5 / medium | 6 | 78,458 | 0.08 |
| **Batch 1** | | **53** | **1,364,218** | **1.14** |

By role, the makers cost $0.95 (83%) and the integrators $0.19. Most tokens are cache reads, about 1.13M of the 1.36M.

**Rate caveat:** `cost_tally.js` prices haiku-5.5 at 1/20 of sonnet-5.5, so TP-01's $0.01 is probably an undercount. Check the rate table before using these numbers to compare models.

## Time

| Stage | Minutes |
|---|---|
| Makers 1 (TP-01, TP-02, TP-03 in parallel) | 3.7, set by TP-03 |
| Merge 1 | 1.1 |
| Makers 2 (TP-04) | 3.3 |
| Merge 2, including export | 1.0 |
| **Batch wall-clock** | **9.2** (00:24:09 to 00:33:18 UTC) |

The critical path is the slowest parallel maker plus the serial TP-04 stage.

## Audit trail

| Card | Branch | Commit | Merge commit | Guard |
|---|---|---|---|---|
| TP-01 | card/TP-01 | bdd91fe | e05b17a | ok, 7 files in game/data/ |
| TP-02 | card/TP-02 | e0f9eb8 | 0ad9b03 | ok, 9 files in game/creatures/ |
| TP-03 | card/TP-03 | f12f52d | 8415140 | ok, 12 files in game/ui/ |
| TP-04 | card/TP-04 | 35c795a | 4786fef | ok, 8 files in game/pool/ |

- Merge 1 removed the card files in `7848a2f`. `tools/check.sh --twice` gave 28/28 tests and 134 asserts on both runs.
- Merge 2 removed the card file in `c67eeb0`. `tools/check.sh --twice --export --shot` gave 38/38 tests and 189 asserts on both runs, and the export succeeded. The screenshot is `build/batch-1-pool.png`.
- Nothing was pushed.

## Retries and failures

- No card failed and none were left out of a merge. Both merges passed on the first run.
- Check runs: TP-01 needed 2; TP-02, TP-03 and TP-04 needed 1 each.
- TP-01's worktree guard refused a chained shell command, and the maker switched to separate calls.
- Leftovers: the local branches `worktree-wf_9cf39a7c-3bf-1/2/3/5` are already merged into main. Godot's import also left 26 `addons/gut/*.import` files modified with no content diff. Neither is committed yet.

Tunables the makers hard-coded as consts. These are for the orchestrator to move into `game/contracts/`:
- CreatureData: `wander_speed_fraction` 0.3, `wander_interval` 2.5 (creature.gd:7, :9)
- PoolRules: `fade_seconds` 1 (creature.gd:13), `shallow_band` 70 (pool.gd:8), `rock_radius` 56 (pool.gd:9)

Makers' notable guesses: `low_hunger_fraction` 0.25, which the GDD does not set; the HUD layout assumes 1280x720; TP-04's quit and restart inputs have no test.

## Human time

- Launching batch 1 and reviewing it: one prompt. Add the minutes by hand.
- GDD brainstorm: not logged yet.

## Where the cost went, and what I'd cut

- About 83% of the cost is in makers, and most of their tokens are cache reads of context. Smaller cards or a slimmer preamble in `conventions.md` would cut that most directly.
- The Opus integrator costs about $0.10 per merge for a mostly mechanical job: guard, merge, check and clean up. Sonnet would probably do it just as well.
- Haiku handled TP-01, a data-only card, cleanly. Similar data cards are good candidates for the cheapest tier, once the rate table is checked.
