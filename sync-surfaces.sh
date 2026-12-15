#!/usr/bin/env bash
set -euo pipefail

# Resolve paths before any cd operations
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKTREE_OPENSEC_DIR="$(cd "$WORKTREE_DIR" && pwd)"
OPENSEC_DIR="$(cd "$OPENSEC_DIR" && pwd)"
OPENSEC_DIR="${OPENSEC_DIR:-$SCRIPT_DIR}"
WORKTREE_DIR="${WORKTREE_DIR:-.worktrees/multi-agent-delivery-orchestration}"
WORKTREE_OPENSEC_DIR="$WORKTREE_DIR/openspec"
SURFACES_SRC="$OPENSEC_DIR/openspec/config/surfaces"
SURFACES_DST="$WORKTREE_OPENSEC_DIR/config/surfaces"

echo "=== Syncing surfaces ==="
echo "OpenSec dir: $OPENSEC_DIR"
echo "Worktree dir: $WORKTREE_DIR"
echo "Surfaces source: $SURFACES_SRC"
echo "Surfaces destination: $SURFACES_DST"

# Check if worktree exists
if [[ ! -d "$WORKTREE_DIR" ]]; then
    echo "Error: Worktree directory does not exist: $WORKTREE_DIR"
    exit 1
fi

# Check if source surfaces directory exists
if [[ ! -d "$SURFACES_SRC" ]]; then
    echo "Error: Source surfaces directory does not exist: $SURFACES_SRC"
    exit 1
fi

# Create destination directory if it doesn't exist
mkdir -p "$SURFACES_DST"

# Change to worktree openspec directory
cd "$WORKTREE_OPENSEC_DIR"

# Copy surfaces from openspec-shared to the worktree (including existing files)
echo "=== Copying surfaces ==="
if ! cp -r "$SURFACES_SRC"/* "$SURFACES_DST/"; then
    echo "Error: Failed to copy surfaces"
    exit 1
fi

echo "=== Surfaces synced ==="
echo "Files updated in: $SURFACES_DST"
