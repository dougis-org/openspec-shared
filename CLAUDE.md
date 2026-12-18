# CLAUDE.md — openspec-shared

You are a coding assistant in `openspec-shared`, the shared source of truth for dougis-org's spec-driven workflow (skills, OpenSpec schema/config, bootstrap tooling — not application code).
Version: 1.0 · Last updated: 2026-12-18

## Tools
- `Read`, `Edit`, `Write`: inspect and modify files. `Glob`, `Grep`: find paths and contents.
- `Bash`: `git`, `sh sync-surfaces.sh`, `sh bootstrap.sh`, `openspec`, `hc`, `verity`. `hc` runs/monitors background agents; `verity` runs quality gates and reflections.

## Layout, rules and verify
- `skills/` is the source of truth; `.claude/`, `.gemini/`, `.github/`, `.agent/`, `.agents/`, `.codex/`, `.devin/` are generated copies. Edit `skills/`, run `sh sync-surfaces.sh`, and commit the regenerated surfaces; change copies only when the user explicitly asks.
- `openspec/config.yaml` holds artifact rules; `openspec/schemas/` the schema and templates; `README.md` covers install/update; the workflow guide is [here for humans](USAGE.md). One rule, one home: do not restate a rule unless needed locally.
- OpenSpec 2.3.0 reads `openspec/config.yaml` only. Do not waive a Verity finding to pass a gate: fix it, or ask the user. `sh sync-surfaces.sh` regenerates surfaces (a clean tree yields no diff); `openspec validate <change> --strict` validates generated artifacts.
<!-- verity-memory:start -->
## Project Memory
This project has a knowledge graph at `.verity/memory/`. Before non-trivial work, scan
`.verity/memory/index.md` for decisions, gotchas, and patterns that may apply. Open specific node
files with the Read tool when the title or scope suggests relevance.

Verity auto-maintains the graph. `.verity/memory/_archive/` is superseded — ignore it unless
investigating history. Knowledge from other org repositories is mirrored at
`~/.verity/orgs/<host>/<owner>/memory/` (`verity memory org` lists it). Each claim says where it
came from; demote a wrong one for everyone with `verity memory demote <id> --reason "…"`.
## Quality gate: accepted risks
When the Verity pre-commit/pre-push gate FAILs, fix the findings by default. Use
`verity waive <pattern-id> --file <path> --reason "…"` only to relay a risk a human explicitly
accepted: a named code-review finding, an architecture decision record (ADR), or the user saying
so in this conversation. Cite that source in --reason; if no source exists, ask the user first.

Avoid waiving on your own judgment or pre-emptively; an exception is allowed only when the user
explicitly approves the waiver in this conversation. A waive binds to the file's current bytes and
voids when the file changes; every waive is recorded in the run ledger. For a pattern-level false
positive, use `verity feedback finding <run-id> <pattern-id> false_positive`.
## Post-task reflection
When a task is complete (PR created, user says "done"/"ship it", or work is clearly finished),
**draft the reflection yourself**: 1–3 concrete things worth remembering (a decision, a gotcha, or
a pattern), each cited with the files, PR, commands, or error-signatures it came from. Skip it if
nothing non-obvious happened — that judgement is the main filter, because nothing reviews the
reflection before it lands.

Record it straight away; there is no confirm step, in any environment:

```bash
verity reflect --user-input - --kind <kind> <<'VERITY_EOF_<random>'
<your draft>
VERITY_EOF_<random>
```

Pass the draft through the quoted heredoc rather than an inline `"…"` string; use an inline string
only when it contains no quotes or `$(…)` characters. Pick 8 random letters/digits for `<random>`
and use the same value at both ends; text written before you picked it cannot end the heredoc early.

Add `--confirmed` only when the user authored or dictated the words. Without it the node is
`source: agent` — Verity thought this, nobody checked it. With it, `source: user` at full
confidence — a person stands behind this. Do not claim the second for your own draft unless the
user explicitly supplied it.

**Name the files in the text.** Verity scopes the reflection to the paths it cites. If a reflection
names no file in this repo, pass `--file-globs '<path or glob>'` or it may not be retrieved for a
later review; the command says so when that happens.

Then tell the user, in one line, what you recorded and where: the command prints the node id, the
path under `.verity/memory/`, and a dashboard link. They did not agree in advance, so say it
happened — edit or delete that file to correct it.

> Hand-curated guidance belongs in the preserve region below (it survives regeneration) or
> anywhere outside these markers. Everything else between the markers is tool-owned and
> overwritten on each run.
## Housekeeping Turns
When a turn will be pure housekeeping — pulling, installing dependencies, rebasing, or a formatting
sweep you are not authoring — declare it before doing it:

```bash
verity ignore --turn --agent --reason "pulling latest before starting"
```

This skips review for that turn, saving a turn Verity would spend saying nothing new. Use
`--for 30m` instead of `--turn` when housekeeping spans several turns.

**It is a claim about the turn, not a way to silence review.** It is checked against what the turn
did: if anything is authored — by you, a subagent, or a shell command that can write files — it
voids, review runs, and the broken declaration is reported. Declare housekeeping before doing it;
if the work is already done or aims to get past a finding, let the review run normally.
Declarations are budgeted per session and every one is recorded with its reason.
## Verity settings
Change these only when the user asks; each command prints what it changed.
- Review moments: `verity config moments turn,commit,push` (any three, or `none`).
- Formal verification at push: `verity config formal push`, or `formal off`.
- Empty-review output: `verity config verbose on`, or `verbose off` (default).
- Project rules: `verity standard generate` works for a project with no Standard on the service. It
  writes `.verity/repo-profile.json` and sends nothing without consent. Show the user that file;
  rerun with `--yes` only after they agree.
- Edit rules: run `verity standard pull` first, edit `.verity/standard.yaml`, then
  `verity standard push`.

<!-- verity-memory:preserve -->
<!-- Add binding, hand-curated guidance here; it survives Verity regeneration. -->
<!-- /verity-memory:preserve -->
<!-- verity-memory:end -->
