# Pipeline audit and cost analysis

_Filled in from the recorded run's logs once the batch finishes._

## What is measured, and where it comes from

| Measure | Source |
|---|---|
| Tokens and dollar cost per agent, per card, per role | `agents/logs/budget-log.csv`, summed from the agents' transcripts by `tools/process/cost_tally.js` at published API rates |
| Wall-clock time per card and per batch | The same rows' first and last transcript timestamps |
| Audit trail: card → branch → commit → merge checks | Each agent's structured result, and `git log` on `main` |
| Retries and failed checks | `check_runs` and `checks` in each maker's result; `first_run_passed` and `not_merged` in each merge |
| Human time | Logged by hand: the GDD brainstorm and the final review |

## Cost by agent

## Time

## Audit trail

## Retries and failures

## Human time

## Where the cost went, and what I'd cut
