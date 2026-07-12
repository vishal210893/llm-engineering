#!/usr/bin/env bash
# harness-setup-init.sh — safe pre-flight for /claude-code-harness:harness-setup init
# Run on your Mac.

set -euo pipefail

PROJECT_DIR="/Users/viskumar/AI/llm-engineering"
cd "$PROJECT_DIR"

#--- STEP 1: locate and verify the harness binary
HARNESS_DIR="$HOME/.claude/plugins/cache/claude-code-harness-marketplace/claude-code-harness/4.12.3/bin"
if ! command -v harness >/dev/null 2>&1; then
  if [ -x "$HARNESS_DIR/harness" ]; then
    export PATH="$HARNESS_DIR:$PATH"
  else
    echo "harness binary not found. In Claude Code, run:"
    echo "  /plugin install claude-code-harness@claude-code-harness-marketplace"
    exit 1
  fi
fi
echo "==> harness version"
harness version

#--- STEP 2: snapshot current state (read-only)
echo "==> harness doctor (before)"
harness doctor || true

#--- STEP 3: back up the existing course-specific CLAUDE.md
#    The skill generates a "minimal" CLAUDE.md and will clobber yours.
if [ -f CLAUDE.md ] && [ ! -f CLAUDE.md.bak ]; then
  cp -p CLAUDE.md CLAUDE.md.bak
  echo "==> Backed up CLAUDE.md -> CLAUDE.md.bak"
fi

#--- STEP 4: replace .claude symlink with a project-local directory
#    (on your Mac it may not be a symlink — this is a no-op if so)
if [ -L .claude ]; then
  echo "==> .claude is a symlink -> $(readlink .claude). Renaming to .claude.symlink.bak"
  mv .claude .claude.symlink.bak
fi
mkdir -p .claude

#--- STEP 5: seed Plans.md if missing (idempotent)
if [ ! -f Plans.md ]; then
  cat > Plans.md <<'EOF'
# Plans

## Active

## Backlog

## Archive
EOF
  echo "==> Created Plans.md"
fi

#--- STEP 6: sync plugin-managed files into the project
echo "==> harness sync --dry-run"
harness sync --dry-run
echo
read -r -p "Apply sync? [y/N] " yn
[[ "$yn" =~ ^[Yy]$ ]] && harness sync

#--- STEP 7: final health check
echo "==> harness doctor (after)"
harness doctor

cat <<'NEXT'

==> Pre-flight done. Next step:

  1. Open Claude Code in this directory:
        cd /Users/viskumar/AI/llm-engineering
        claude
  2. Inside that session, run:
        /claude-code-harness:harness-setup init
     Claude will use the existing files (Plans.md, .claude/) and write the
     project-specific settings.json + hook shims. Your CLAUDE.md.bak is
     preserved — restore from it if the generated CLAUDE.md is worse than
     your course-specific one.
NEXT
