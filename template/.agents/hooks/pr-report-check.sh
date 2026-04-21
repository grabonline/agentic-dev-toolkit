#!/bin/bash
# ============================================================
# PR Stakeholder-Report Guard — PreToolUse Hook
# Blockt `gh pr create --body ...` wenn Pflicht-Sektionen fehlen.
# Kein Block bei `gh pr create` ohne --body (dann zieht PR-Template).
# Config: .agents/config.env → PR_REQUIRED_SECTIONS
# ============================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="$SCRIPT_DIR/../config.sh"
[ -f "$CONFIG" ] && source "$CONFIG"

INPUT=$(cat)
CMD=$(echo "$INPUT" | sed -n 's/.*"command" *: *"\([^"]*\)".*/\1/p')

# Nur bei gh pr create greifen
echo "$CMD" | grep -qE 'gh[[:space:]]+pr[[:space:]]+create' || exit 0

# Ohne --body → Template-File wird gezogen, OK
echo "$CMD" | grep -qE '\-\-body' || exit 0

# Default-Sektionen falls config nicht geladen
REQUIRED="${PR_REQUIRED_SECTIONS:-Fixes #
Was ich gemacht habe
Wie du das selber testen kannst
Was vorher anders war}"

missing=""
while IFS= read -r section; do
  [ -z "$section" ] && continue
  if ! echo "$INPUT" | grep -qF "$section"; then
    missing="${missing}\n  - ${section}"
  fi
done <<< "$REQUIRED"

if [ -n "$missing" ]; then
  echo -e "🔴 STOP: PR-Body fehlt Stakeholder-Report-Pflicht-Sektionen:${missing}" >&2
  echo "Template: .github/pull_request_template.md" >&2
  echo "Tipp: gh pr create OHNE --body zieht das Template-File automatisch." >&2
  exit 2
fi

exit 0
