---
name: get-next-project-issue
description: Read-only lookup of the next unblocked, unassigned issue in the tracker configured in AGENTS.md. Makes no branch, doc edit or PR.
license: MIT
metadata:
  author: ai-agent-setup
  version: "2.0"
---

# Get Next Project Issue

The tracker is the source of truth; `docs/` phase documents only inform issue creation. This skill queries and reports. It never creates branches, edits docs or opens PRs.

## Steps

1. Read `skills/issue-tracker/SKILL.md`, select the provider from the `## Issue tracker` section of `AGENTS.md` (ask the user if it is missing), and read only that provider's reference.
2. Run the reference's **next** operation, including its paging and blocker checks. Request key, summary, status and links only; never request descriptions.
3. Drop issues blocked by an unresolved link. Prefer an issue already assigned to the user and in progress, then the top-ranked unassigned one.
4. Report the pick as `<KEY>: <summary> (<status>)`, plus up to two alternates on one line each. If nothing is unblocked, say so and name what blocks the top candidates.
5. Offer to start it with `openspec-propose` (assigning is left to that skill).
