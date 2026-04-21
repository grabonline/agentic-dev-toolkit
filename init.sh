#!/bin/bash
# Agentic Dev Toolkit — Project Init
# Usage:
#   ./init.sh                    # Neues Projekt im CWD anlegen (fragt Name)
#   ./init.sh --upgrade          # Bestehendes Vision-Projekt auf Code-Ready heben
#   ./init.sh --help

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE="$SCRIPT_DIR/template"

die() { echo "ERROR: $*" >&2; exit 1; }
info() { echo "→ $*"; }
ok() { echo "✓ $*"; }

# ------------------------------------------------------------
# Args
# ------------------------------------------------------------
UPGRADE=0
case "${1:-}" in
  --help|-h)
    sed -n '2,7p' "$0" | sed 's/^# \?//'
    exit 0
    ;;
  --upgrade)
    UPGRADE=1
    ;;
esac

# ------------------------------------------------------------
# Prompt helpers
# ------------------------------------------------------------
ask() {
  local prompt="$1"; local default="${2:-}"; local answer
  if [ -n "$default" ]; then
    read -r -p "$prompt [$default]: " answer
    echo "${answer:-$default}"
  else
    read -r -p "$prompt: " answer
    echo "$answer"
  fi
}

ask_choice() {
  local prompt="$1"; shift
  local options=("$@")
  local default="${options[0]}"
  local answer
  read -r -p "$prompt [$(IFS=/; echo "${options[*]}"), default=$default]: " answer
  answer="${answer:-$default}"
  for opt in "${options[@]}"; do
    [ "$opt" = "$answer" ] && echo "$answer" && return 0
  done
  die "invalid choice: $answer (valid: ${options[*]})"
}

# ------------------------------------------------------------
# Upgrade mode (existing project vision → prototype/production)
# ------------------------------------------------------------
if [ "$UPGRADE" = "1" ]; then
  [ -f ".agents/config.sh" ] || die "no .agents/config.sh in CWD — not an agentic-dev-toolkit project"
  # shellcheck disable=SC1091
  source .agents/config.sh
  info "Upgrading project: $PROJECT_NAME (current phase: $PHASE)"

  NEW_PHASE=$(ask_choice "New phase" prototype production)
  MIN_DEV_PORT=$(ask "Min Dev-Port (convention >=3020)" "3020")
  FORBIDDEN_PORTS=$(ask "Forbidden Ports (space-separated, blank=none)" "")

  # Config aktualisieren
  sed -i "s/^PHASE=.*/PHASE=\"$NEW_PHASE\"/" .agents/config.sh
  sed -i "s/^MIN_DEV_PORT=.*/MIN_DEV_PORT=\"$MIN_DEV_PORT\"/" .agents/config.sh
  sed -i "s/^FORBIDDEN_PORTS=.*/FORBIDDEN_PORTS=\"$FORBIDDEN_PORTS\"/" .agents/config.sh

  ok "Phase → $NEW_PHASE, MIN_DEV_PORT=$MIN_DEV_PORT, FORBIDDEN_PORTS=$FORBIDDEN_PORTS"
  ok "Edit AGENTS.md: Projekt-Status-Block anpassen, vorhandene Ressourcen eintragen."
  exit 0
fi

# ------------------------------------------------------------
# Fresh init
# ------------------------------------------------------------
echo "=== Agentic Dev Toolkit — Project Init ==="
echo

PROJECT_NAME=$(ask "Project name (ordnername)")
[ -n "$PROJECT_NAME" ] || die "project name required"

TARGET="./$PROJECT_NAME"
[ ! -d "$TARGET" ] || die "directory $TARGET already exists"

STAKEHOLDER=$(ask "Stakeholder name (z.B. 'Product Owner' oder Vorname)" "Stakeholder")
PHASE=$(ask_choice "Phase" vision prototype production)
PROJECT_TYPE=$(ask_choice "Project type" frontend backend fullstack cli)
CLI_TOOL=$(ask_choice "Agentic CLI" claude codex kimi none)

# Code-ready-spezifisch
if [ "$PHASE" = "vision" ]; then
  MIN_DEV_PORT="n/a"
  FORBIDDEN_PORTS=""
  DEV_PORT="n/a"
  PROD_URL="n/a"
  TEST_FRAMEWORK="none"
  DATABASE="none"
  DEPLOY_MODE="none"
  INSTALL_PLAYWRIGHT=0
else
  MIN_DEV_PORT=$(ask "Min Dev-Port (convention >=3020)" "3020")
  FORBIDDEN_PORTS=$(ask "Forbidden Ports (space-separated, blank=none)" "")
  DEV_PORT="$MIN_DEV_PORT"
  PROD_URL=$(ask "Prod-URL (blank=none)" "n/a")
  TEST_FRAMEWORK=$(ask_choice "Tests" playwright vitest jest none)
  DATABASE=$(ask_choice "Database" postgres sqlite none)
  DEPLOY_MODE=$(ask_choice "Deploy" none preview "preview+prod")
  INSTALL_PLAYWRIGHT=0
  [ "$TEST_FRAMEWORK" = "playwright" ] && INSTALL_PLAYWRIGHT=1
fi

# ------------------------------------------------------------
# Copy template
# ------------------------------------------------------------
info "Creating $TARGET"
cp -r "$TEMPLATE" "$TARGET"
cd "$TARGET"

# ------------------------------------------------------------
# Replace placeholders in all text files
# ------------------------------------------------------------
info "Replacing placeholders"
# Escape for sed (slashes in URLs)
esc() { printf '%s' "$1" | sed 's/[\/&]/\\&/g'; }

find . -type f \( -name "*.md" -o -name "*.sh" -o -name "*.yml" -o -name "*.yaml" -o -name "*.json" \) -print0 |
while IFS= read -r -d '' f; do
  sed -i \
    -e "s/{{PROJECT_NAME}}/$(esc "$PROJECT_NAME")/g" \
    -e "s/{{STAKEHOLDER}}/$(esc "$STAKEHOLDER")/g" \
    -e "s/{{PHASE}}/$(esc "$PHASE")/g" \
    -e "s/{{PROJECT_TYPE}}/$(esc "$PROJECT_TYPE")/g" \
    -e "s/{{MIN_DEV_PORT}}/$(esc "$MIN_DEV_PORT")/g" \
    -e "s/{{FORBIDDEN_PORTS}}/$(esc "$FORBIDDEN_PORTS")/g" \
    -e "s/{{DEV_PORT}}/$(esc "$DEV_PORT")/g" \
    -e "s/{{PROD_URL}}/$(esc "$PROD_URL")/g" \
    -e "s/{{TEST_FRAMEWORK}}/$(esc "$TEST_FRAMEWORK")/g" \
    -e "s/{{DATABASE}}/$(esc "$DATABASE")/g" \
    -e "s/{{DEPLOY_MODE}}/$(esc "$DEPLOY_MODE")/g" \
    "$f"
done

chmod +x .agents/hooks/*.sh .agents/scripts/*.sh

# ------------------------------------------------------------
# CLI-Adapter
# ------------------------------------------------------------
case "$CLI_TOOL" in
  claude)
    info "Configuring Claude Code (.claude/settings.json)"
    mkdir -p .claude
    # CLAUDE.md = symlink auf AGENTS.md (single source of truth)
    ln -s AGENTS.md CLAUDE.md
    cat > .claude/settings.json <<'JSON'
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          { "type": "command", "command": "$CLAUDE_PROJECT_DIR/.agents/hooks/bash-guard.sh", "timeout": 5 },
          { "type": "command", "command": "$CLAUDE_PROJECT_DIR/.agents/hooks/pr-report-check.sh", "timeout": 5 }
        ]
      },
      {
        "matcher": "Write|Edit|MultiEdit",
        "hooks": [
          { "type": "command", "command": "$CLAUDE_PROJECT_DIR/.agents/hooks/env-guard.sh", "timeout": 5 }
        ]
      }
    ]
  }
}
JSON
    # Claude Code erwartet subagents in .claude/agents/
    mkdir -p .claude/agents
    ln -s ../../.agents/subagents/verify-app.md .claude/agents/verify-app.md
    ok "Claude Code ready. CLAUDE.md → AGENTS.md (symlink)"
    ;;
  codex)
    info "Codex nutzt AGENTS.md direkt — keine zusätzliche Config."
    echo "ℹ️  Hooks via Codex-CLI noch nicht unterstützt — .agents/hooks/ sind Dokumentation + Guard-Logik für den Agent." >&2
    ;;
  kimi)
    info "Kimi-CLI: AGENTS.md direkt nutzbar, Hook-Integration offen."
    echo "ℹ️  Prüfe Kimi-CLI-Config-Optionen für Hook-Registrierung." >&2
    ;;
  none)
    info "Kein CLI-Adapter — nutze AGENTS.md manuell."
    ;;
esac

# ------------------------------------------------------------
# Dependency install
# ------------------------------------------------------------
if [ "$INSTALL_PLAYWRIGHT" = "1" ]; then
  info "Installing Playwright"
  [ -f package.json ] || npm init -y >/dev/null
  npm i -D @playwright/test >/dev/null
  npx playwright install chromium >/dev/null 2>&1 || echo "⚠️  Playwright browser-install failed — run manually: npx playwright install"
  ok "Playwright installed"
fi

# ------------------------------------------------------------
# Git init
# ------------------------------------------------------------
if [ ! -d .git ]; then
  info "git init"
  git init -q
  cat > .gitignore <<'GIT'
node_modules/
.env
.env.local
*.log
dist/
build/
.DS_Store
test-results/
playwright-report/
GIT
  git add -A
  git commit -q -m "chore: bootstrap via agentic-dev-toolkit" 2>/dev/null || echo "ℹ️  git commit skipped (user.email/user.name nicht gesetzt). Später selbst committen."
fi

# ------------------------------------------------------------
# Summary
# ------------------------------------------------------------
echo
ok "Project ready: $TARGET"
echo
echo "Next:"
echo "  cd $TARGET"
case "$CLI_TOOL" in
  claude) echo "  claude  # start Claude Code" ;;
  codex)  echo "  codex   # start Codex" ;;
  kimi)   echo "  kimi    # start Kimi-CLI" ;;
esac
echo "  # First prompt: 'Lies AGENTS.md, Status-Block verstehen, lass uns planen.'"
echo
if [ "$PHASE" = "vision" ]; then
  echo "Hinweis: Phase=vision — keine Deploy-/Port-Checks aktiv."
  echo "Wenn Code-Phase startet: ./init.sh --upgrade im Projekt-Root."
fi
