# Token-efficiency exploration — findings (not a proposal)

**Status:** exploration result. No implementation, no artifact graph change.
**Date:** 2026-12-18
**Scope:** every remaining token cost in the `openspec-shared` setup **except** the PR review
agent skill and its requirement, which are owned by
[`dougis-org/agent-templates#9`](https://github.com/dougis-org/agent-templates/issues/9) and
[`dougis-org/openspec-shared#23`](https://github.com/dougis-org/openspec-shared/issues/23).
Those two are excluded on purpose and referenced only where they change the answer.

---

## Where the tokens go

```
                  EVERY SESSION (this repo)                EVERY CHANGE CYCLE
                  ┌──────────────────────────┐            ┌───────────────────────────┐
  always-on      │ verity CLAUDE.md block    │            │ instruction payloads       │
  (paid even     │   5,642 B  (org-wide)     │            │   7,889 B  (5 artifacts)   │
   when nobody    │ project guide   1,732 B  │            │ skill bodies               │
   touches the   │ skill catalog   1,432 B  │            │  20,346 B  (4 phases)      │
   workflow)     │ command catalog   660 B  │            │ artifact writes   ~7,100 B │
                 │ ────────────────────────  │            │ apply re-reads    ~4,400 B │
                 │           9,493 B ≈ 2.4k  │            │ ──────────────────────     │
                 │             tokens          │            │        ~39,700 B ≈ 9.9k   │
                 └──────────────────────────┘            │           tokens           │
                                                        └───────────────────────────┘
```

Two different bills, and the first one is the one nobody optimises: the always-on block is paid
in **every** session of **every** repo in the org, including sessions that never touch the
workflow.

---

## A. Correctness findings (not token costs — they break the flow)

**A1 — `init-change.sh` → `/opsx:propose` fails.**
`init-change.sh` runs `openspec new change <name>`; the propose skill (step 4) runs it again.
The CLI has no idempotent flag — the second call exits 1:

```
✖ Error: Change 'probe-dup' already exists at .../openspec/changes/probe-dup
```

The README's documented path (scaffold with `scripts/init-change.sh`, then propose) therefore
breaks on step 4. Fix: the propose skill must skip creation when the directory already exists.

**A2 — branch naming disagrees across three files.**

| Source | Branch | Base |
| --- | --- | --- |
| `init-change.sh` | `opsx/<change-name>` | current `HEAD` of the primary checkout |
| `skills/openspec-propose` | `<name>` | `origin/<default-branch>` |
| `skills/openspec-apply-change` | `<name>` | — |

Two branches for one change, and a base that may be stale. The archive skill later deletes
"`<feature-branch>`" — it cannot know which one to delete.

**A3 — `init-change.sh` branches from `HEAD`, not the remote default.**
The README tells users to check out the default branch and pull first, but the script does it for
nobody: `git worktree add -b opsx/<name>` takes the current checkout's HEAD. A change started from
a stale branch carries stale history.

---

## B. Token opportunities outside the two issues' scope

| # | Opportunity | Evidence | Est. saving | Quality risk | Effort |
| --- | --- | --- | --- | --- | --- |
| B1 | Shrink the verity `CLAUDE.md` block to a pointer + the 3 commands | 5,642 B / 110 lines, identical in every org repo | −4.5 KB **per session, org-wide** | none (tool-owned; needs a verity-side change) | upstream |
| B2 | Split `get-next-project-issue` into discovery (read-only) and doc-sync (write) | 8,459 B body; the doc-sync half is ~4 KB and is dead weight when the user only wants the next issue | −4 KB on the common path | low | S |
| B3 | Scope the apply-phase reads to the scenarios the current task references | apply reads every `specs/**/*.md`; `tasks.md` already carries requirement → scenario → task traceability | −2…4 KB on multi-capability changes | low (needs a lookup, not a scan) | M |
| B4 | Give the explore phase a read budget | the explore skill has no depth guidance: "explore the actual codebase" | unbounded today | low | S |
| B5 | Make `design.md` optional for small changes | 1 artifact = 1.2 KB instruction + ~1.5 KB written + ~1.5 KB re-read | −4 KB on small changes | **medium** — design decisions get lost; needs a "skip only when" rule | M + schema support |
| B6 | Cap the first pre-commit review's diff | the first review diffs `<default>...HEAD` + `HEAD` — the whole branch; later reviews are already incremental | proportional to branch size | medium — the whole-branch sweep is deliberate | S |
| B7 | Trim skill/command catalog entries | 7 skills + 4 commands = 1,432 B + 660 B of descriptions, 11 catalog rows for 4 phases | −400…700 B per session | low — descriptions are the trigger surface, must keep trigger words | S |
| B8 | Strip review-comment HTML before analysis | Codacy bodies carry `<sub>…</sub>` and a UUID comment tail | small per review | none | S (mostly inside #9's output contract) |

**B1 is the headline.** It is the only item that is both large and free of quality risk: it is
paid in every session of every repo, and it is not this repo's code — it is the block the `verity`
CLI writes between `<!-- verity-memory:start -->` and `<!-- verity-memory:end -->`. The block
duplicates what the Verity docs already say (reflect, waive, config, standard). A pointer version
("scan `.verity/memory/index.md`; commands: `verity reflect|waive|ignore|config|standard`") would
cost ~600 B instead of 5,642 B. That is an upstream request, not a change here.

---

## C. Deliberately not proposed

- **Two-stage propose/apply with a clean context** — already tracked in
  [`openspec-shared#20`](https://github.com/dougis-org/openspec-shared/issues/20). It is a token
  win (fresh context instead of a bloated one) and a process change; not re-opened here.
- **The pre-commit reviewer vs. the new toolkit** — `skills/openspec-review-code` (2,075 B) and the
  aspect-based toolkit overlap. Open question in #23; deciding it inside #9's scope.
- **The plugin preflight gate** — `pr-review-toolkit:review-pr` stays a hard gate until #23 lands
  a spec delta. Weakening it here would be exactly the kind of quiet gate-dropping this workflow
  exists to prevent.
- **Splitting `tests.md` into the repo's tests** — the artifact is the plan and the review aid;
  merging them was already rejected in the 2026-11-21 design round.

---

## Open questions

1. Is B5 (optional `design.md`) worth a schema change to the artifact graph, given the archive
   step and the traceability rules assume five artifacts? The schema has no "conditional artifact"
   concept today — `skip_specs` is the only precedent, and it exists only for specs.
2. Does B6 need the review to stay whole-branch, or is a "last commit + branch summary" enough to
   keep the sweep while shrinking the read?
3. B2 changes a skill's public shape (`get-next-project-issue` → two skills). Do downstream repos
   reference the old name? (`bootstrap.sh` copies skills by directory name, so a rename is a
   breaking change for anyone pinning the skill name.)
4. Who owns B1 — the Verity service, or a local override that survives regeneration? The Verity
   docs say hand-curated guidance belongs outside the markers, but the markers are what the block
   is made of.

---

## Next step

Nothing here is implemented. The natural next move is a proposal covering **A1–A3** (correctness,
small) and **B2, B3, B4, B7** (token, low risk) — the rest either need a schema decision (B5), a
review-mechanics decision (B6), or an upstream owner (B1). Say which and I will take it through
`/opsx:propose`.
