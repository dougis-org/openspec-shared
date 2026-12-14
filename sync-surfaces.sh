#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

OPENSEC_DIR="${OPENSEC_DIR:-.}"
WORKTREE_DIR="${WORKTREE_DIR:-.worktrees/multi-agent-delivery-orchestration}"
SURFACES_DIR="$WORKTREE_DIR/openspec/config/surfaces"

echo "=== Syncing surfaces ==="
echo "OpenSec dir: $OPENSEC_DIR"
echo "Worktree dir: $WORKTREE_DIR"

# Check if worktree exists
if [[ ! -d "$WORKTREE_DIR" ]]; then
    echo "Error: Worktree directory does not exist: $WORKTREE_DIR"
    exit 1
fi

# Change to worktree directory
cd "$WORKTREE_DIR/openspec"

# Copy surfaces from openspec-shared to the worktree
echo "=== Copying surfaces ==="
cp -r "$OPENSEC_DIR/openspec/config/surfaces/"* "$SURFACES_DIR/" 2>/dev/null || true

echo "=== Surfaces synced ==="
echo "Files updated in: $SURFACES_DIR"
