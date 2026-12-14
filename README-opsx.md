# Opsx Command Suite

Multi-agent delivery orchestration commands for Openspec.

## Commands

### `/opsx:deliver`
Orchestrates the full multi-agent delivery workflow. Spawns parallel sub-agents for all phases:
- Explore: Define work and create TDD/BDD tests
- Propose: Generate complete proposal with design, specs, and tasks
- Apply: Define work, commit changes, and open PR
- Archive: Create PR, monitor to merge, and prune worktree

**Usage:**
```bash
/opsx:deliver
```

### `/opsx:explore`
Explore phase - defines work using TDD/BDD approach.

**Usage:**
```bash
/opsx:explore
```

### `/opsx:propose`
Propose phase - generates complete proposal with design, specs, and tasks.

**Usage:**
```bash
/opsx:propose
```

### `/opsx:apply`
Apply phase - defines work, commits changes, and opens PR.

**Usage:**
```bash
/opsx:apply
```

### `/opsx:archive`
Archive phase - creates PR, monitors to merge, and prunes worktree. Uses lightest model (Haiku) for efficiency.

**Usage:**
```bash
/opsx:archive
```

## Workflow

1. **Explore**: Define work scope and create acceptance tests (TDD/BDD)
2. **Propose**: Generate comprehensive proposal with design, specs, and tasks
3. **Apply**: Implement work, commit changes, open PR for review
4. **Archive**: Create archive PR, monitor through merge, prune resources

## Multi-Agent Orchestration

Each command spawns a dedicated sub-agent (`hc-*`) that works in parallel with other phases. The harness agent coordinates overall progress and monitors PRs through CI, review comments, and auto-merge.

## Configuration

The workflow uses the worktree at `.worktrees/multi-agent-delivery-orchestration/openspec/` to maintain isolation and track progress.
