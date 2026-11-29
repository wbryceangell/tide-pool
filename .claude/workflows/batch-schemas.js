export const meta = {
  name: 'batch-schemas',
  description: 'Returns the result schemas every Tide Pool batch uses; runs no agents',
}

// One copy of the result shapes, so every batch and the audit read the same fields.
// A batch loads them with workflow({ scriptPath: '<repo>/.claude/workflows/batch-schemas.js' }).

const str = (description) => ({ type: 'string', description })
const list = (items, description) => ({ type: 'array', items, description })
const obj = (properties, required) => ({ type: 'object', properties, required: required || Object.keys(properties) })

const CHECK = obj({
  command: str('the command as run, such as tools/check.sh'),
  passed: { type: 'boolean' },
  detail: str('one line: test counts, the failing step or test'),
})

const MAKER = obj({
  card: str('card id, such as TP-02'),
  passed: { type: 'boolean', description: 'true only if every done_when item is met and the commit is made' },
  branch: str('card/<card id>'),
  commit: str('commit hash, or empty if none'),
  files_written: list({ type: 'string' }, 'repo-relative paths'),
  done_when: list(obj({
    item: str("one condition from the card's done when, in a few words"),
    met: { type: 'boolean' },
    evidence: str('the test, check, or screenshot that shows it, or why not'),
  }), "the card's done when, split into its conditions"),
  checks: list(CHECK, 'each check run on the final commit'),
  check_runs: { type: 'integer', description: 'how many full tools/check.sh runs this card took' },
  screenshot: str('path of the screenshot the card asks for, or empty'),
  tunables_needed: list(obj({
    shape: str('CreatureData or PoolRules'),
    field: str('field name'),
    default: { type: 'number' },
    const_at: str('file:line of the named const standing in for it'),
  }), 'numbers that need a new contract field'),
  needs_outside: list(obj({
    folder: str('the folder or contract file that must change'),
    change: str('what must change'),
    blocking: { type: 'boolean' },
  }), 'contract changes and changes in other folders'),
  guesses: list(str('a number or behaviour the card or GDD left open, and the value chosen'), 'guesses the orchestrator should confirm'),
  notes: str('anything else the orchestrator must know, or empty'),
})

const INTEGRATOR = obj({
  merged: list({ type: 'string' }, 'card ids merged'),
  not_merged: list(obj({
    card: str('card id'),
    reason: str('why it was refused or failed'),
  })),
  first_run_passed: { type: 'boolean', description: 'true if the first check on the merged tree passed with no fix or rerun' },
  main_fast_forwarded: { type: 'boolean' },
  main_head: str('main commit hash after the merge'),
  checks: list(CHECK, 'each check run on the merged tree'),
  screenshot: str('path of the screenshot of the merged main scene, or empty'),
  cleanup: list({ type: 'string' }, 'card files, branches, and worktrees removed'),
  notes: str('anything else the orchestrator must know, or empty'),
})

return { MAKER, INTEGRATOR }
