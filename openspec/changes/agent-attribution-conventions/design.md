## Context

- Relevant architecture / dependencies / interfaces touched: `skills/issue-tracker` (naming contract), the propose, apply, archive and `pr-reviewer` skills, `init-change.sh`, `README.md`, `USAGE.md`, generated surfaces.

## Goals / Non-Goals

- Technical goals and non-goals beyond the proposal: see proposal.

## Decisions

### Decision 1: One home for naming and attribution

- Chosen / alternatives considered / rationale and trade-offs: `issue-tracker/SKILL.md` holds prefixes, branch, title, footer and trailers; other skills point to it. Repeating the table in each skill would drift.
- Proposal element addressed: In Scope, `skills/issue-tracker`.
- Requirements and testability (functional / non-functional): agent-attribution requirements; checked by search for the old formats.

### Decision 2: `init-change.sh` takes the prefix as a required fourth argument

- Chosen / alternatives considered / rationale and trade-offs: `<change-name> <TRACKER> <KEY> <prefix> [site]`. An environment variable or auto-detection would hide which harness was used. Old calls fail.
- Proposal element addressed: In Scope, `init-change.sh`.
- Requirements and testability (functional / non-functional): branch naming; `tests/init-change.test.sh`.

### Decision 3: An existing change branch is reused

- Chosen / alternatives considered / rationale and trade-offs: before creating a branch, look for `<any prefix>/<lowercase-key>-<name>` or the legacy `<KEY>/<name>`, locally and then on `origin`. A second branch per harness would split a change.
- Proposal element addressed: constraints on apply in another harness and on legacy branches.
- Requirements and testability (functional / non-functional): "Apply in another harness reuses the branch"; `tests/init-change.test.sh`.

### Decision 4: Archive automation filters follow the new names

- Chosen / alternatives considered / rationale and trade-offs: `jira.md` skips branches matching `*/<key>-archive-*` and titles starting `[<KEY>] docs: archive `. A change whose own name starts `archive-` would be skipped too; accepted.
- Proposal element addressed: archive doc-PR naming.
- Requirements and testability (functional / non-functional): documented rule; configured by the Jira owner.

## Risks / Trade-offs

- Technical risk / impact / mitigation: see proposal.

## Rollback / Mitigation

- Trigger and steps / data migration / verification after rollback: revert the PR; branches already created keep working because existing branches are reused.

## Operational Blocking Policy

- Escalation path and timeout for blocked CI, security, or required reviews: ask Doug when a required check or review thread cannot be cleared by a fix.

## Open Questions

- Technical questions only: none.
