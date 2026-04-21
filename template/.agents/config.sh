# Agentic Dev Toolkit — Project Config
# Wird von init.sh befüllt, von Hooks gesourced.

PROJECT_NAME="{{PROJECT_NAME}}"
PHASE="{{PHASE}}"               # vision | prototype | production
MAIN_BRANCH="main"

# Dev-Server-Ports (nur relevant ab Phase=prototype)
MIN_DEV_PORT="{{MIN_DEV_PORT}}"
FORBIDDEN_PORTS="{{FORBIDDEN_PORTS}}"  # space-separated, z.B. "3001 3002"

# PR-Report-Pflicht-Sektionen (Strings die im PR-Body vorkommen müssen)
PR_REQUIRED_SECTIONS="Fixes #
Was ich gemacht habe
Wie du das selber testen kannst
Was vorher anders war"
