# {{PROJECT_NAME}}

## Projekt-Status

- **Phase:** {{PHASE}} <!-- vision | prototype | production -->
- **Typ:** {{PROJECT_TYPE}} <!-- frontend | backend | fullstack | cli -->
- **Deploy:** {{DEPLOY_MODE}} <!-- none | preview | preview+prod -->
- **Tests:** {{TEST_FRAMEWORK}} <!-- playwright | vitest | jest | none -->
- **Datenbank:** {{DATABASE}} <!-- postgres | sqlite | none -->
- **Prod-URL:** {{PROD_URL}}
- **Dev-Port:** {{DEV_PORT}}

Vorhandene Ressourcen (bei Bedarf eintragen):
- DB-URL: _tbd_
- API-Keys: _tbd_
- Auth-Setup: _tbd_

## Rollen

- **{{STAKEHOLDER}}** — Auftraggeber, entscheidet Features, reviewt PRs, testet im Preview
- **Agent** — du (Claude/Codex/Kimi/...), setzt um, fragt bei Unklarheiten

## Sicherheit

- DB-Queries: immer parameterisiert (+ Mandanten-Filter falls Multi-Tenant)
- Keine Secrets im Code oder `.env` im Git
- `DROP TABLE/SCHEMA/DATABASE` verboten
- Code auf main nur via PR+Merge (direkter Push nur für Docs/Specs)
- `npm run dev` nur auf Port >= {{MIN_DEV_PORT}}

## Kommunikation mit {{STAKEHOLDER}}

- Bei Unklarheiten fragen — lieber einmal zu viel als falsch bauen
- Test-Idee als Klartext **vor dem Schreiben** abstimmen

## Development Loop

Abhängig von Phase:

### Phase: vision
1. Idee verstehen → Plan mit {{STAKEHOLDER}} abstimmen
2. AGENTS.md erweitern (Architektur-Skizze, erste Komponenten)
3. Sobald echter Code kommt: `./init.sh --upgrade` → Phase auf `prototype`

### Phase: prototype
1. Issue lesen → Plan Mode → Plan mit {{STAKEHOLDER}} abstimmen
2. Worktree: `./.agents/scripts/worktree.sh create <issue-nr> <slug>`
3. Tests schreiben (Test-Idee vorher mit {{STAKEHOLDER}} abstimmen)
4. Code bis Tests grün
5. Commit + Push + PR mit Stakeholder-Report

### Phase: production
Wie prototype, plus:
6. Merge → Auto-Deploy Preview → {{STAKEHOLDER}} GUI-Check
7. Prod-Deploy erst NACH grünem Preview-Check
8. Cleanup Worktree erst NACH grünem Prod

## Testen (wenn Phase >= prototype)

- Echter User-Flow mit {{TEST_FRAMEWORK}}, nie `fetch()`/Shortcuts
- Test-Idee Klartext an {{STAKEHOLDER}} BEVOR Code
- Tests gegen Test-DB/Schema, nie Prod
- Subagent `verify-app` verifiziert autonom nach Change

## Issues → PRs

- Zusammengehörige Issues bündeln
- Feature-Branches regelmässig `git merge main`
- DB-Migrationen: Dry-Run zuerst, Rollback-Plan bereit

## Stakeholder-Report (Pflicht im PR-Body)

Template: `.github/pull_request_template.md`  
Hook: `.agents/hooks/pr-report-check.sh` blockt `gh pr create --body` ohne Pflicht-Sektionen

## Automatisiertes Enforcement

- `.agents/hooks/bash-guard.sh` — blockt DROP, direkter main-Push, verbotene Dev-Ports
- `.agents/hooks/env-guard.sh` — blockt Write/Edit auf `.env` (erlaubt `.env.example`)
- `.agents/hooks/pr-report-check.sh` — blockt PR ohne Stakeholder-Report
