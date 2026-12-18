# Token-efficient setup review (design)

## Intent
Cut the tokens an agent spends per change (propose → apply → archive) without weakening a single
quality gate. Same gates as before: human-approved proposal, BDD/TDD, pre-commit review,
review-before-auto-merge, CI-equivalent validation, atomic archive via doc-branch PR.

## Measured baseline (before)
Bytes an agent loads for one change cycle, excluding the change's own artifacts:

| Source | Bytes |
|---|---|
| `openspec instructions` payloads, 5 artifacts (full JSON) | 14,353 |
| Skill bodies: propose + apply + archive + pr-reviewer | 20,125 |
| Artifact templates (written into every change) | 4,010 |
| `openspec/config.yaml` rules (injected per artifact) | 2,214 |

35% of every instruction payload was CLI metadata (`planningHome`, `root`, `dependencies`,
`resolvedOutputPath`) the agent never reads.

## Findings
1. **Rules had several homes.** `auto-merge` appeared in 6 files, the two-iteration cap in 4, the
   definition of done in 5, `Closes #N` in 4. Drift was already visible: the tasks template said
   "Process … do not restate them here" and then restated 8 process steps, citing *"apply skill,
   step 8"* — a step number that breaks on any renumbering.
2. **The instruction payload carried its own metadata.** ~4.6 KB per change of JSON fields the
   agent cannot use.
3. **The same rule appeared three times in one payload.** The non-functional-requirement
   discipline was in the schema instruction, in a config rule and in an HTML comment inside the
   spec template (which also risks leaking boilerplate into generated artifacts).
4. **A contract gap.** `openspec-apply-change` claimed `pr-reviewer` runs a `review-pr` sub-agent
   before auto-merge, and `openspec/specs/enforced-pr-review-gate/spec.md` requires it — but
   `pr-reviewer` never invoked it. The gate was documented, not implemented.

## Design
1. **One rule, one home.** Process mechanics live in `skills/`; artifact constraints live in
   `openspec/config.yaml`; schema/format text in `openspec/schemas/`. `config.yaml` says so at
   the top, and the proposal approval gate is stated once (in the propose skill, which enforces
   it) with a pointer from the config rule.
2. **Tasks artifacts carry work, not process.** The tasks template keeps Ownership, Execution,
   Traceability and a Workflow follow-up section; the process sections are gone and the header
   points at the two skills that own them. No step numbers survive.
3. **Lean instruction payloads.** The propose skill fetches
   `jq '{instruction, rules, template, context, outputPath}'` and ignores the rest; the build
   order comes from `openspec status`, not from `dependencies`.
4. **Templates slimmed.** `proposal.md` merges Scope and What Changes; `spec.md` loses the
   duplicated NFR comment; `tests.md` loses stray frontmatter; `design.md` loses a brittle
   cross-reference.
5. **The review gate is now implemented.** `pr-reviewer` Priority 2 spawns the
   `pr-review-toolkit:review-pr` sub-agent and addresses its findings before auto-merge, as the
   spec requires; the auto-merge row now also requires the findings to be addressed.
6. **Docs reference instead of restate.** `USAGE.md` is a phase guide with pointers to the
   skills; `README.md` and `README-opsx.md` state the real commands and arguments.
7. **No retired model pin.** `opsx-archive` used the retired `claude-3-haiku-20240307`; the model
   is now optional (`HC_ARCHIVE_MODEL`), otherwise the `hc-archive` template chooses.

## Result

| Source | Before | After | Change |
|---|---|---|---|
| Instruction payloads (full JSON) | 14,353 | 12,480 | −13% |
| Instruction payloads (as the skill reads them) | 14,353 | 7,889 | **−45%** |
| Skill bodies (propose + apply + archive + pr-reviewer) | 20,125 | 20,263 | +0.7% (review pass added) |
| Artifact templates | 4,010 | 3,027 | −25% |
| `openspec/config.yaml` | 2,214 | 1,660 | −25% |
| `USAGE.md` | 12,548 | 8,353 | −33% |

## Deliberately unchanged
- The five-artifact graph (`tests.md` stays separate; it aids review).
- The `pr-review-toolkit:review-pr` preflight gate — the repo's own spec makes a missing plugin
  a halt, so weakening it needs a spec delta, not a skill edit.
- Every quality gate: approval, BDD/TDD, pre-commit review, review-before-auto-merge, CI
  validation, atomic archive.
