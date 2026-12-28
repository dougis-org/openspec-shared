## Issue

[TOOLS-7](https://dougis.atlassian.net/browse/TOOLS-7)

## Why

- Problem statement: Apply preflight requires the Claude Code marketplace skill `pr-review-toolkit:review-pr`, which bootstrap cannot install. The PR reviewer falls back to unresolved threads when the plugin is missing, leaving that path without the automated review required by the gate.
- Why now / impact: `dougis-org/agent-templates` now publishes a self-contained toolkit that can review PRs across all seven supported surfaces without requiring a marketplace plugin.
- Current vs desired behavior: Bootstrap should install the portable reviewer, and OpenSpec should use it to review the open PR. Preflight still halts with recovery guidance if no usable reviewer is available. Auto-merge still waits for a completed review, addressed findings and PR comments, and green required checks; unresolved issues after two fix-and-push iterations still go to the user.
- Constraints, assumptions, edge cases: Copy files rather than symlinking them, keep reruns idempotent, and leave ownership of the toolkit upstream. Assume the existing shared submodule is available locally when offline. If the toolkit fetch fails because the network or ref is unavailable, warn with the pinned ref and retry instructions, continue bootstrapping other assets, and preserve any installed toolkit and adapters. A first offline install leaves review-dependent phases blocked, not the other phases.

## Scope

### In Scope

- Fetch a pinned revision of `dougis-org/agent-templates` into a temporary location and copy the root `pr-review-toolkit/` and the matching adapters to their respective paths for `.agent/`, `.agents/`, `.claude/`, `.codex/`, `.devin/`, `.gemini/`, and `.github/`. Recommend a shallow Git fetch of the exact commit into a temporary checkout, with a tracked `pr-review-toolkit.ref` in `openspec-shared`, initially pinned to `030d61429677f24326be1687b973f928a89bd5e5`. The existing `update.sh` submodule bump should pick up a changed pin and refresh the toolkit and adapters together. A failed fetch must not retire or overwrite the last usable install.
- Point the OpenSpec config and schema to the updated apply and PR reviewer skills. The skills should use the installed toolkit; for an untrusted PR, load the driver and its supporting files from the same trusted ref or checkout, not from the PR under review.
- Use the format defined by upstream `pr-review-toolkit/OUTPUT.md` and `MIGRATION.md`: one JSON object under `# PR Review Summary`, with `blocking`, `warning`, or `suggestion` findings and `status: complete|incomplete`. This supersedes the ticket's legacy “Critical / Important / Suggestions / Strengths” wording. Neither an incomplete report nor an unresolved-thread-only pass satisfies the automated review gate.
- Cover pinned installation, repeat runs, pin updates, and failed fetches in the bootstrap tests. Document the dependency and recovery path in `README.md`, `USAGE.md`, and `CLAUDE.md`; update the published capability through a delta synced during OpenSpec archive.

### Out of Scope (non-goals)

- Forking the upstream toolkit, copying unrelated upstream assets, or changing the findings and CI conditions for auto-merge.
- Replacing `skills/openspec-review-code` in this change. It checks local changes before commits, focuses on complexity, duplication, and code quality, and uses a different report contract from the pull request gate.

### New Capabilities

- None; portable reviewer installation supports the existing gate.

### Modified Capabilities

- `enforced-pr-review-gate` — supply the portable toolkit through bootstrap and use it for apply preflight and the required structured PR review, without weakening the gate, monitoring, or escalation.

## Risks

- Risk / impact / mitigation: A partially refreshed toolkit or mismatched adapters can break preflight or review parsing. Fetch and verify the complete pinned bundle before replacing installed files, and preserve the current install if fetching fails.
- Risk / impact / mitigation: Reviewing an untrusted PR using its own toolkit could let the PR change the rules used to review it. Load the toolkit from the pinned, trusted source and treat the PR as evidence only.

## Open Questions

- Should the implementation use the recommended shallow Git fetch and tracked SHA pin, or a commit-pinned GitHub archive fetch instead? (Needed from: proposal reviewer; blocker for apply: yes.)
- Confirm that `openspec-review-code` should remain a separate pre-commit check, with any consolidation deferred to a separate change. (Needed from: proposal reviewer; blocker for apply: no.)

## Change Control

If scope changes after approval, update `proposal.md`, `design.md`, `specs/**/*.md`, and `tasks.md` before implementation starts.
