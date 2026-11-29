# Task cards

One card per maker. The orchestrator writes the cards from the GDD; a card's file stays here until its branch merges, and the integrator deletes it in the merge, so this folder holds only work still to do.

## Format

```
task: <id> <title>   maker: <content | creatures | pool | ui>   folders: <paths it may write>
reads: <GDD sections by name in design/gdd.md>, agents/conventions.md, game/contracts/
needs: <cards that must be merged first, or main>
done when: <testable result, ending with the full check; visual cards end with a screenshot looked at>
size: <S about 1.5M tokens | M about 4M>
model: <opus | sonnet | haiku>   effort: <low | medium | high>
```

A card can add a short **Notes** section for anything the maker would otherwise guess.

## Models and efforts

| Work | Model | Effort |
|---|---|---|
| Orchestrator: GDD, contracts, cards, review | opus | medium |
| Integrator | opus | medium |
| Code cards | sonnet | medium |
| Data typed from a table in the GDD | haiku | low |

## How a batch runs

A batch is one workflow (`.claude/workflows/batch-<n>.js`), launched from a session in this repo:

1. Makers whose folders don't overlap run at once, each as the `maker` agent type (`.claude/agents/maker.md`) on its card's model and effort, in its own git worktree on `card/<id>`.
2. A card passes only when a full `tools/check.sh` ends `check: PASS` on its commit: import, GUT suite, the real start of the main scene, and the folder guard.
3. The integrator runs `tools/checks/guard.js` on each passing branch, merges them with `--no-ff` on `merge/<batch>`, deletes their card files, and runs `tools/check.sh --twice` (the last merge also exports the Windows build, launches it, and screenshots the pool). Main fast-forwards only when everything passes.
4. Every agent returns a structured result (`.claude/workflows/batch-schemas.js`). The orchestrator reads only those, then sums the run's cost with `node tools/process/cost_tally.js --append`.

**Refine limits.** A maker gets two fixes per failing check, then stops and reports. The integrator gets one fix pass per merge, then leaves the failing card out.
