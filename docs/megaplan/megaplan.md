# Multi-agent orchestration toolkit + ICM starter workspace

## What this is

A portable, harness-agnostic agent setup: tool-neutral global instructions, role skills (`mao-*`)
and an agent-run setup procedure that translates them into each harness's native local config.
It doubles as a reusable starter
workspace for ICM (Interpretable Context Methodology, Jake Van Clief —
https://github.com/RinDig/Interpretable-Context-Methodology), where ICM's folder structure acts as the
agent orchestration.

## What already exists

As-built:

- Portable core (b08): `core/AGENTS.md` (global instructions, roles by tier), seven role skills
  (`core/skills/mao-{scout,mechanical,implementer,hard-implementer,reviewer,verifier,documenter}`),
  `core/skills/mao-setup` (agent-run install/uninstall procedure with backups and a manifest; offers
  optional skills `verify`, `megaplan`, `flow-map`, `chimera` (b15), `session-modes`, `progress-display`
  and `item-report` (b25); skips skills the harness already
  sees, never touches another harness's copies, and matches harnesses by name (b18)) and
  the opt-in `core/skills/second-brain-interface` template.
- Shared policies
  (`docs/policies.md`: roles, tiers, access levels, permission philosophy).
- Reusable ICM starter workspace (b05, 2026-09-27): starter/ — a copyable template (CONTEXT.md + five
  generalized stage contracts + setup questionnaire); this repo's own structure is the worked example.
- docs/megaplan/ planning system (megaplan skill): glossary, done ledger — b01 closed 2026-09-25 with
  the hybrid ICM architecture decision (ICM stages organize work, role agents execute it).
- Hybrid ICM structure (b02, 2026-09-26): root AGENTS.md (layer 0) + CONTEXT.md (layer 1) +
  stages/01-intake…05-release stage contracts; work items flow intake → design → implement → verify →
  release.
- Outsider-ready docs (b10): README, `flow-map.md`, `CONTRIBUTING.md` and GitHub templates.
- Git repo on `main` with origin remote `https://github.com/Gamebreack/multi-agent-orchestration.git`;
  feature branches stay local and merge into a single development branch (`dev`), the only branch pushed and PRed to `main`
  (GitHub auto-delete of head branches is off) (b17);
  versions are tags plus GitHub releases whose notes come from `CHANGELOG.md`, following
  `CONTRIBUTING.md` (Releasing) (b12, 2026-11-06). Commits run pre-commit hooks
  (`.pre-commit-config.yaml`: secret scan, whitespace/YAML hygiene, doc line limits, absolute-home-path
  guard) (b14, 2026-11-18); one `pre-commit install` also installs a push hook
  (`scripts/hooks/pre_push.sh`: checks every pushed commit for `.env` files, home paths incl. symlink
  targets and binary files, doc limits) and commits reject `.env` files (b20–b22, 2026-11-29).
- Negatives: no installer scripts, no per-harness files, no manager/orchestrator role, no model IDs.

When an item changes what exists, edit the line it affects rather than appending a new one.
