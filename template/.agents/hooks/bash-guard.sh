#!/bin/bash
# ============================================================
# Bash Guard — PreToolUse Hook
# Blockt: main push/commit, DROP, verbotene Dev-Ports
# Config: .agents/config.env
# ============================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="$SCRIPT_DIR/../config.sh"
[ -f "$CONFIG" ] && source "$CONFIG"

MAIN_BRANCH="${MAIN_BRANCH:-main}"
MIN_DEV_PORT="${MIN_DEV_PORT:-}"
FORBIDDEN_PORTS="${FORBIDDEN_PORTS:-}"

INPUT=$(cat)
CMD=$(echo "$INPUT" | sed -n 's/.*"command" *: *"\([^"]*\)".*/\1/p')

# DROP-Statements blocken (immer)
if echo "$CMD" | grep -qE 'DROP[[:space:]]+(TABLE|SCHEMA|DATABASE)'; then
  echo "🔴 STOP: DROP-Befehle sind verboten! Stakeholder fragen." >&2
  exit 2
fi

# Direkten Push auf main blocken
if echo "$CMD" | grep -qE "^git push.*$MAIN_BRANCH$|^git commit.*--branch $MAIN_BRANCH"; then
  echo "🔴 STOP: Direkter Commit/Push auf $MAIN_BRANCH verboten! Feature-Branch nutzen." >&2
  exit 2
fi

# Dev-Port-Check (nur wenn MIN_DEV_PORT gesetzt — in Phase=vision nicht relevant)
if [ -n "$MIN_DEV_PORT" ] && echo "$CMD" | grep -qE 'npm run (dev|start)'; then
  PORT=$(echo "$CMD" | grep -oE '(--port|--p|-p)[[:space:]]+[0-9]+|--port=[0-9]+|--p=[0-9]+|-p=[0-9]+|PORT=[0-9]+' | grep -oE '[0-9]+' | head -1)

  if [ -z "$PORT" ]; then
    echo "🔴 STOP: \`npm run dev\` ohne Port verboten (Default kollidiert). Nutze \`-- -p $MIN_DEV_PORT\` oder höher." >&2
    exit 2
  fi

  # Forbidden Ports
  for fp in $FORBIDDEN_PORTS; do
    if [ "$PORT" = "$fp" ]; then
      echo "🔴 STOP: Port $PORT ist belegt (FORBIDDEN_PORTS=$FORBIDDEN_PORTS). Nutze Port >= $MIN_DEV_PORT." >&2
      exit 2
    fi
  done

  if [ "$PORT" -lt "$MIN_DEV_PORT" ]; then
    echo "🔴 STOP: Port $PORT < $MIN_DEV_PORT nicht erlaubt." >&2
    exit 2
  fi
fi

exit 0
