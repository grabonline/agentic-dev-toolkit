#!/bin/bash
# Worktree-Helper für Issue-basierte parallele Arbeit.
# Jeder Tab/Session arbeitet in eigenem Worktree (isolierter Branch + Files),
# parallele Arbeit an verschiedenen Issues ohne git-checkout-Kollisionen.
#
# Usage:
#   ./.agents/scripts/worktree.sh create <issue-nr> <slug>
#   ./.agents/scripts/worktree.sh cleanup <issue-nr>
#
# Beispiel:
#   ./.agents/scripts/worktree.sh create 42 login-fix
#     → erzeugt ../tab-42 mit branch fix/42-login-fix, basierend auf origin/main
#
#   ./.agents/scripts/worktree.sh cleanup 42
#     → löscht ../tab-42 + lokalen branch fix/42-*  (NACH Prod-Deploy!)
#
# Cleanup erst nach Prod-grün, nicht nach PR-Merge — falls Stakeholder im
# Preview-Check noch Bug findet, muss Branch greifbar bleiben.

set -euo pipefail

die() { echo "ERROR: $*" >&2; exit 1; }

MODE="${1:-}"
ISSUE="${2:-}"

[ -n "$MODE" ] || die "usage: $0 {create|cleanup} <issue-nr> [slug]"
[ -n "$ISSUE" ] || die "issue-nr required"

REPO_ROOT="$(git rev-parse --show-toplevel 2>/dev/null)" || die "not a git repo"
MAIN_REPO=$(git -C "$REPO_ROOT" worktree list --porcelain | awk '/^worktree/ {print $2; exit}')
WORKTREE_PATH="$MAIN_REPO/../tab-$ISSUE"

MAIN_BRANCH="${MAIN_BRANCH:-main}"

case "$MODE" in
  create)
    SLUG="${3:-}"
    [ -n "$SLUG" ] || die "slug required for create (e.g. 'login-fix')"
    BRANCH="fix/$ISSUE-$SLUG"

    [ ! -d "$WORKTREE_PATH" ] || die "worktree already exists: $WORKTREE_PATH"

    echo "→ fetching origin/$MAIN_BRANCH…"
    git -C "$MAIN_REPO" fetch origin "$MAIN_BRANCH" --quiet

    echo "→ creating worktree $WORKTREE_PATH on branch $BRANCH"
    git -C "$MAIN_REPO" worktree add "$WORKTREE_PATH" -b "$BRANCH" "origin/$MAIN_BRANCH"

    echo ""
    echo "✓ Ready. Next step:"
    echo "    cd $WORKTREE_PATH"
    echo ""
    echo "Issue:  #$ISSUE"
    echo "Branch: $BRANCH"
    echo "Path:   $WORKTREE_PATH"
    ;;

  cleanup)
    [ -d "$WORKTREE_PATH" ] || die "no worktree at $WORKTREE_PATH (already cleaned up?)"

    echo "→ removing worktree $WORKTREE_PATH"
    git -C "$MAIN_REPO" worktree remove "$WORKTREE_PATH" --force

    BRANCH=$(git -C "$MAIN_REPO" branch --list "fix/$ISSUE-*" | sed 's/[ *]//g' | head -1)
    if [ -n "$BRANCH" ]; then
      echo "→ deleting local branch $BRANCH"
      git -C "$MAIN_REPO" branch -D "$BRANCH" 2>/dev/null || echo "  (branch already gone)"
    fi

    echo ""
    echo "✓ Cleaned up tab-$ISSUE"
    ;;

  *)
    die "unknown mode: $MODE (use create|cleanup)"
    ;;
esac
