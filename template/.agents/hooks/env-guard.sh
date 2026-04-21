#!/bin/bash
# ============================================================
# Env Guard — PreToolUse Hook (Write|Edit)
# Verhindert Schreiben in .env Dateien
# ============================================================

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | sed -n 's/.*"file_path" *: *"\([^"]*\)".*/\1/p')

# Templates ohne Secrets explizit erlauben
if echo "$FILE_PATH" | grep -qE '\.env\.(example|sample|template)$'; then
  exit 0
fi

if echo "$FILE_PATH" | grep -qE '\.env(\.|$)'; then
  echo "🔴 STOP: .env Dateien dürfen NICHT geschrieben werden! Secrets gehören nicht in den Code." >&2
  exit 2
fi

exit 0
