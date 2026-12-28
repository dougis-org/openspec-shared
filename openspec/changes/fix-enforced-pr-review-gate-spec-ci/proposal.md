## Issue

Jira project: `TOOLS` (see `AGENTS.md`). No Jira MCP is connected in this session; `devin/no-ticket-fix-enforced-pr-review-gate-spec-ci` is an approval branch pending a Jira key.

## Why

- Problem statement: The canonical enforced PR review gate spec uses the delta heading `## ADDED Requirements` and has no `## Purpose`. The test workflow does not run OpenSpec validation.
- Why now / impact: OpenSpec 2.3.0 reported `2 passed, 1 failed` under strict validation, although the shell suites pass. An invalid canonical spec can therefore survive CI.
- Current vs desired behavior: Restore the canonical spec structure without changing review policy and run the same strict OpenSpec check in CI so invalid artifacts fail the test workflow.
- Constraints, assumptions, edge cases: Preserve every existing requirement and scenario. Use the repository's OpenSpec 2.3.0 version in CI, keep existing shell test coverage, and ensure an invalid spec returns a failing CI result rather than being silently skipped.

## Scope

### In Scope

- Correct the title and canonical `## Purpose` and `## Requirements` headings in `openspec/specs/enforced-pr-review-gate/spec.md`.
- Add `openspec validate --all --strict` to `.github/workflows/test.yml` with a pinned OpenSpec version.
- Verify strict validation on valid artifacts and confirm invalid artifacts cause a nonzero result.

### Out of Scope (non-goals)

- Changing review policy, plugin requirements, auto-merge behavior, branch protection, or reusable workflow pinning.

### New Capabilities

- `openspec-ci-validation` — fail repository CI when strict OpenSpec validation rejects its artifacts.

### Modified Capabilities

- None. The `enforced-pr-review-gate` repair restores canonical formatting only; it does not change a requirement.

## Risks

- Risk / impact / mitigation: Unpinned CLI drift could break CI independently of repository changes. Use the same pinned release locally and in CI and check that the repaired spec exposes its existing requirements.

## Open Questions

- None. The strict validator should fail the test workflow without changing branch protection rules.

## Change Control

If scope changes after approval, update `proposal.md`, `design.md`, `specs/**/*.md`, and `tasks.md` before implementation starts.
