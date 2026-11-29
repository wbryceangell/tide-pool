export const meta = {
  name: 'tide-pool-batch-1',
  description: 'Tide Pool batch 1: content, creatures and UI makers in parallel, merge; then the pool maker, merge, export',
  phases: [
    { title: 'Makers 1', detail: 'TP-01 content, TP-02 creatures, TP-03 UI in parallel' },
    { title: 'Merge 1' },
    { title: 'Makers 2', detail: 'TP-04 pool, on the merged main' },
    { title: 'Merge 2', detail: 'full check twice, Windows export, screenshot' },
  ],
}
// Launch from a session whose working directory is this repo, so the maker type and the worktrees are this repo's.
const REPO = 'C:/Users/wbryc/OneDrive/Desktop/game_dev/games/tide-pool'
const S = await workflow({ scriptPath: `${REPO}/.claude/workflows/batch-schemas.js` })
const BATCH = 'batch-1'
// id: [card file, model, effort], copied from each card's model and effort lines.
const CARDS = {
  'TP-01': ['agents/cards/TP-01-species-and-pool-rules.md', 'haiku', 'low'],
  'TP-02': ['agents/cards/TP-02-creatures-seek-eat-and-starve.md', 'sonnet', 'medium'],
  'TP-03': ['agents/cards/TP-03-hud-and-results.md', 'sonnet', 'medium'],
  'TP-04': ['agents/cards/TP-04-the-pool-runs-a-whole-tide.md', 'sonnet', 'medium'],
}
const results = { makers: {}, integrators: [] }

const maker = (id, phase) => agent(
  `Do card ${CARDS[id][0]} (agents/conventions.md, "Starting your card", tells you the rest). Work on branch card/${id} in your own git worktree, started from current main (git switch -c card/${id} main). Commit there when the card's "done when" passes; don't push or merge. Write only your card's folders; report anything needed outside them in needs_outside. Return the MAKER schema.`,
  { agentType: 'maker', isolation: 'worktree', model: CARDS[id][1], effort: CARDS[id][2], schema: S.MAKER, label: id, phase },
).then((r) => { results.makers[id] = r; return r })

const integrator = (stage, ids, last) => agent(
  `You are the integrator for Tide Pool ${BATCH}, ${stage}. Work in the main checkout at ${REPO}. For each of ${ids.map((i) => 'card/' + i).join(', ')}: run node tools/checks/guard.js card/<id> and leave out any card that fails it. Create merge/${BATCH} from main (or reset it to main if it exists) and merge each passing card branch with --no-ff. Delete each merged card's file from agents/cards/ in one commit on the merge branch. Then run tools/check.sh --twice${last ? ' --export --shot res://game/pool/pool.tscn build/batch-1-pool.png, and Read the screenshot: it must show the pool, the creatures, and the HUD' : ''}. If a check fails, make at most one fix pass on the merge branch and rerun; if it still fails, leave out the card whose folder fails (not_merged) and rerun. Fast-forward main to merge/${BATCH} only when the check passes, then delete the merged card branches, merge/${BATCH}, and their worktrees under .claude/worktrees/. Never push. Return the INTEGRATOR schema.`,
  { agentType: 'maker', model: 'opus', effort: 'medium', schema: S.INTEGRATOR, label: `integrator:${stage}`, phase: stage },
).then((r) => { results.integrators.push(r); return r })

phase('Makers 1')
const wave1 = await parallel(['TP-01', 'TP-02', 'TP-03'].map((id) => () => maker(id, 'Makers 1')))
const passed1 = ['TP-01', 'TP-02', 'TP-03'].filter((id, i) => wave1[i] && wave1[i].passed)
log(`Makers 1 passed: ${passed1.join(', ') || 'none'}`)
if (!passed1.length) return results

phase('Merge 1')
const m1 = await integrator('Merge 1', passed1, false)
if (!m1 || !m1.main_fast_forwarded || passed1.some((id) => !m1.merged.includes(id))) {
  log('Merge 1 did not merge every card; TP-04 needs them all, so the batch stops here')
  return results
}

phase('Makers 2')
const pool = await maker('TP-04', 'Makers 2')
if (!pool || !pool.passed) return results

phase('Merge 2')
await integrator('Merge 2', ['TP-04'], true)
return results
