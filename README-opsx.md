# Opsx Command Suite

Multi-agent delivery orchestration for OpenSpec. Each command runs a phase as a dedicated
sub-agent through the `hc` (human-in-command) core; the harness agent coordinates and monitors.

> The `opsx-*` scripts in this repo are **repo-local** — they need the `hc` templates
> (`hc-explore`, `hc-propose`, `hc-apply`, `hc-archive`) registered on the machine. Downstream
> repos get the same phases as agent commands (`.claude/commands/opsx/`, `.github/prompts/`,
> `.agent/workflows/`, `.gemini/commands/opsx/`) generated from `skills/` by `sh sync-surfaces.sh`.

## Commands

| Command | Arguments | Effect |
| --- | --- | --- |
| `opsx-explore` | `[idea or problem] [--no-stop]` | Explore: frame the problem, surface open questions |
| `opsx-propose` | `[change-name] [--no-stop]` | Propose: scaffold the change, generate all five artifacts |
| `opsx-apply` | `[change-name] [--no-stop]` | Apply: implement the tasks, drive the PR to merge |
| `opsx-archive` | `[change-name] [--no-stop]` | Archive: sync specs, publish the archive PR, prune branches |
| `opsx-deliver` | `[request] [--no-stop]` | Run all four phases in sequence in the delivery worktree |

`--no-stop` starts the phase in the background (`hc run --bg --name <name>`), so the harness
agent keeps working and the phase can be monitored with `hc ls` / `hc read`. Without it, `hc run`
waits for the phase to finish.

`opsx-deliver` runs every phase sequentially in `$WORKTREE_DIR`
(default `.worktrees/multi-agent-delivery-orchestration`) and fails fast if that worktree does
not exist — create it first.

## Workflow

1. **Explore** — frame the problem; no implementation.
2. **Propose** — `proposal.md`, `design.md`, `specs/**/*.md`, `tasks.md`, `tests.md`.
3. **Apply** — implement the tasks, open the PR, drive it to merge.
4. **Archive** — sync delta specs, publish the archive PR, prune branches.

## Configuration

- `HC_ARCHIVE_MODEL` — pins the model for the archive phase (a cheap one is enough). Unset, the
  `hc-archive` template picks its own default.
