# OpenSpec Spec-Driven Development Workflow Guide

How the `sdd-with-feedback-loop` schema carries a change from idea to archived spec.

**Process lives in the skills.** `skills/` is the single source of truth for *how* each phase
runs; this guide covers *what* each phase produces and why. When the two disagree, the skill wins.

| Phase | Command | Skill (source of truth) | Produces |
| --- | --- | --- | --- |
| 1. Explore | `/opsx:explore` | `openspec-explore` | problem framing, open questions, ASCII diagrams |
| 2. Propose | `/opsx:propose` | `openspec-propose` | `proposal.md`, `design.md`, `specs/**/*.md`, `tasks.md`, `tests.md` |
| 3. Apply | `/opsx:apply` | `openspec-apply-change` (with `openspec-review-code`, `pr-reviewer`) | merged PR, green checks |
| 4. Archive | `/opsx:archive` | `openspec-archive-change` | synced specs, archived change, pruned branches |

---

## Workflow Overview

The lifecycle is a strict, feedback-driven pipeline: one source of truth for planning, design,
specs, tasks, implementation and QA. Feedback from local pre-commit reviews, validation failures
or PR reviews loops execution back to earlier phases.

```mermaid
flowchart TD
    %% Define styles
    classDef phase fill:#ebf5ff,stroke:#1e40af,stroke-width:2px;
    classDef tool fill:#f3f4f6,stroke:#4b5563,stroke-width:1px,stroke-dasharray: 5 5;

    A[Start: Idea or Problem] --> B[Phase 1: Explore]
    B -->|/opsx-explore| C[Thinking & Discovery]
    C -->|No Code! ASCII, Spikes, Architecture| D{Crystallized?}
    D -->|No| C
    D -->|Yes| E[Phase 2: Propose]

    E -->|/opsx-propose| F[Scaffold Change]
    F --> G[Generate 5 Artifacts in Dependency Order]
    G --> H[proposal.md ➔ design.md ➔ specs.md ➔ tasks.md ➔ tests.md]
    H --> I[Phase 3: Apply / Implement]

    I -->|/opsx-apply| J[Preparation: Git Sync & Push Feature Branch]
    J --> K[Execution: BDD/TDD Loop]
    K --> L[Quality Gate: Pre-Commit Sub-Agent Review]
    L -->|openspec-review-code| M{Issues Found?}
    M -->|Yes| N[Address Complexity/Duplication/Quality]
    N --> K
    M -->|No| O[Commit & Validate Locally]

    O --> P[Local CI-equivalent validation]
    P -->|Tests, Build, Lint, Security, Coverage| Q{All pass?}
    Q -->|No| K
    Q -->|Yes| R[PR & Autonomous Loop]

    R --> S[Push & Open PR]
    S --> T[Enable Auto-Merge immediately]
    T --> U[Autonomous Polling Loops: Comments & CI Checks]
    U --> V{CI/Comments Blocked?}
    V -->|Yes| W[Address ➔ Validate Locally ➔ Push ➔ Re-poll]
    W --> U
    V -->|No / Merged| X[Phase 4: Post-Merge & Archive]

    X -->|/opsx-archive| Y[Sync Spec Deltas ➔ Archive Directory]
    Y --> Z[Doc Branch & Doc PR with Auto-Merge]
    Z --> AA[Local Cleanup: Fetch & Prune Branches]
    AA --> AB[Done!]

    class B,E,I,P,R,X phase;
    class C,F,L,U,Y,Z tool;
```

---

## Phase 1: Explore

Curious, open-threaded and grounded: understand the problem space, map integration points, list
risks and unknowns. ASCII diagrams are the visual tool of choice.

> [!WARNING]
> **Explore mode is for thinking, not implementing.** No application code is written or modified.
> The only files that may be created are conceptual notes or ASCII architecture diagrams.

Transition to the proposal phase once the shape of the change crystallizes. See
`skills/openspec-explore/SKILL.md`.

## Phase 2: Propose

Generate the five artifacts in strict dependency order so that every architectural detail, edge
case, BDD acceptance scenario and test plan is locked in before code is written.

```mermaid
flowchart LR
    A[proposal.md] --> B[design.md]
    B --> C[specs/**/*.md]
    C --> D[tasks.md]
    D --> E[tests.md]

    style A fill:#fef3c7,stroke:#d97706
    style B fill:#fef3c7,stroke:#d97706
    style C fill:#fef3c7,stroke:#d97706
    style D fill:#fef3c7,stroke:#d97706
    style E fill:#fef3c7,stroke:#d97706
```

Each artifact is generated from the schema, never hand-written from memory:

```bash
openspec status --change "<change-name>"            # build order
openspec instructions <artifact> --change "<change-name>" --json
```

The returned payload carries the `template`, the `instruction`, the `rules` (from
`openspec/config.yaml`) and the `context`. Those are **constraints for the author**, not text to
copy — a generated artifact never keeps template boilerplate.

Two gates live in this phase:

- **Approval.** The proposal needs explicit human approval before design, specs, tasks or apply
  proceed. The one exception — an explore session where every open question was resolved and the
  user then says to proceed — is defined in `skills/openspec-propose/SKILL.md`.
- **Scope control.** If scope changes after approval, `proposal.md`, `design.md`, `specs/**/*.md`
  and `tasks.md` are updated before implementation continues.

See `skills/openspec-propose/SKILL.md`.

## Phase 3: Apply

Implement `tasks.md` with BDD/TDD, then drive the PR to merge. The mechanics — worktree isolation,
issue lifecycle, pre-commit review, validation, PR triage — are owned by
`skills/openspec-apply-change/SKILL.md`; the PR loop itself by `skills/pr-reviewer/SKILL.md`.

In outline:

1. Work in `.worktrees/<change-name>`, never the primary checkout.
2. Per task: failing test first → minimal code → refactor → tick the checkbox.
3. Before every commit: `openspec-review-code` in a sub-agent; apply the clearly-correct findings.
4. Run the repo's CI-equivalent checks (tests, build, lint/static analysis, security, coverage);
   all must pass before any push.
5. Open the PR with the title `[<KEY>] <title>` (the issue key from `.openspec.yaml`) and the attribution footer, then let `pr-reviewer` drive it to merge.

> [!IMPORTANT]
> Apply is complete only when the PR is merged with every required check passing. A failing
> required check is fixed in code — never waived, lowered, skipped or disabled. The change as a
> whole is done only after the archive stage completes.

## Phase 4: Archive

Owned by `skills/openspec-archive-change/SKILL.md`:

1. Verify the PR is merged, CI passed and comments are resolved; finalize `tasks.md`.
2. Sync approved delta specs into `openspec/specs/`, fixing relative links to the archive location.
3. Move the change to `openspec/changes/archive/YYYY-MM-DD-<name>/` in a **single commit**.
4. Publish through a `<prefix>/<key>-archive-<name>` branch and PR with auto-merge — never push
   directly to the default branch.
5. From the primary checkout: `git worktree remove .worktrees/<name>`, `git fetch --prune`,
   `git branch -d <feature-branch> <archive-branch>`.

---

## Artifacts

| Artifact | Purpose | Rules live in |
| --- | --- | --- |
| `proposal.md` | why, scope, risks, open questions, change control | `openspec/config.yaml` → `rules.proposal` |
| `design.md` | decisions mapped to proposal elements, rollback, blocking policy | `openspec/config.yaml` → `rules.design` |
| `specs/**/*.md` | delta specs with Given/When/Then scenarios | `openspec/config.yaml` → `rules.specs` |
| `tasks.md` | one checkbox per task, verification, traceability | `openspec/config.yaml` → `rules.tasks` |
| `tests.md` | one test case per behavior, mapped to task and scenario | the schema instruction for `tests` |

Templates and per-artifact instructions live in
`openspec/schemas/sdd-with-feedback-loop/`.

## Agent Rules

- **Phase discipline**: no application code during Explore or Propose.
- **No placeholders**: artifacts are fully fleshed out, never `TODO` text.
- **Traceability**: `tasks.md` carries requirement → scenario → task; `tests.md` cases map to tasks
  and scenarios.
- **Process lives in the skills**: reference them from artifacts; do not restate them.

## Command Reference

| Command | Arguments | Effect |
| --- | --- | --- |
| `/opsx:explore` | `<idea or problem>`, `--no-stop` | explore phase as a background sub-agent |
| `/opsx:propose` | `<change-name>`, `--no-stop` | scaffold the change and generate all artifacts |
| `/opsx:apply` | `<change-name>`, `--no-stop` | implement the tasks and drive the PR to merge |
| `/opsx:archive` | `<change-name>`, `--no-stop` | sync specs, archive, clean up |
| `/opsx:deliver` | `<request>`, `--no-stop` | run all four phases in sequence |

`--no-stop` runs the phase in the background; monitor it with `hc ls` and stop it with
`hc stop <name>`. See [`README-opsx.md`](README-opsx.md) for the command suite.
