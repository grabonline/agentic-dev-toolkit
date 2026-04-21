# Agentic Dev Toolkit

Bootstrap-Kit für neue Projekte mit agentischem Dev-Flow. Tool-agnostisch: funktioniert mit Claude Code, Codex, Kimi-CLI, DeepSeek etc.

## Idee

Ein neues Projekt = `./init.sh` → Workflow steht. Kein erneutes Zusammenbasteln von CLAUDE.md, Hooks, PR-Template, Worktree-Script, Playwright-Setup.

## Was drin ist

- **AGENTS.md** mit Projekt-Status-Block (Phase, Typ, Deploy, Ressourcen) — Modell liest das und weiss woran es ist
- **Hooks** (bash-guard, env-guard, pr-report-check) — Safety-Net
- **Worktree-Script** — Issue-basierte parallele Arbeit
- **Subagent verify-app** — autonome Verifikation nach Code-Change
- **PR-Template** mit Stakeholder-Report-Sektionen
- **GitHub Actions** (Review, Test) — modellagnostisch via ENV

## Zwei Modi beim Init

- **Vision** — nur Idee, nix gebaut. Planning-Files + AGENTS.md. Keine Ports, kein Deploy.
- **Code-ready** — voller Flow wie grabonline-platform.

Upgrade Vision → Code-ready: `./init.sh --upgrade` im Projekt.

## Quickstart

```bash
./init.sh
# fragt: Name, Phase, Typ, Stakeholder, CLI, (optional) Port/Deploy/Tests
# legt Projekt an, installiert Deps, ersetzt Platzhalter
```

## Status

Experimental. Siehe [grabonline/grabonline-platform#52](https://github.com/grabonline/grabonline-platform/issues/52).
