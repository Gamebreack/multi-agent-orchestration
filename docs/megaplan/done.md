# Done

Only the operator writes in this file. One line per item that leaves the backlog, whether it was
finished or superseded; append only. An item is not finished until its line is here.

| ID | Date | Verified |
|---|---|---|
| b01 | 2026-09-25 | Operator reviewed the two-path pilot and the verification panel (PASS), fixed both OPTIONAL notes, and locked in the hybrid ICM architecture (ICM stages + specialist agents).
| b02 | 2026-09-26 | Operator approved the hybrid ICM structure after a pre-push verification panel (FIX REQUIRED → five findings fixed → re-verified PASS); root AGENTS.md/CONTEXT.md + stages/01–05 now govern repo work.
| b03 | 2026-09-26 | Operator approved the B+ separation after panel verification: docs/policies.md is the canonical shared-policy home (roles, permissions, verification, model routing, prerequisites); README slimmed to a front door; legacy-json archived; versions reconciled. |
| b07 | 2026-09-27 | Operator approved the safe V2 migration after panel verification (no authority widening, 475 rules conserved): 8 agents on native V2 permissions arrays + merged model form; latent V1 config fields fixed; oc-preset/TSVs follow. |
| b04 | 2026-09-27 | Operator approved the KISS cross-harness installers after panel verification (backup-collision and purge-abort fixed and behaviorally proven): ./install.sh + ./uninstall.sh <harness>, backup-then-copy, byte-identical match-check removal, --purge; config wiring stays manual. |
| b05 | 2026-09-27 | Operator approved the starter workspace after panel verification (acceptance + security clean; boundary optional notes fixed or accepted): starter/ ships a copyable hybrid-ICM template with questionnaire and worked-example wiring. |
| b06 | 2026-09-27 | Operator accepted the final repo-wide review after all findings were fixed and re-verified (templates de-personalized, honest validation matrix, no-commit rule on Antigravity): the toolkit ships complete — backlog empty. |
| b11 | 2026-11-05 | Operator approved the starter/worked-example consistency fixes after fresh-verifier PASS (one SHOULD-FIX and one OPTIONAL fixed): stage-relative table paths, stage 04 finding routing, ledger format matches done.md, backlog.md points to single rule homes. |
| b12 | 2026-11-06 | Operator approved the single-home verification ladder (core/AGENTS.md step 8: trivial one-line low-risk untracked self-check, any other change or tracked item gets a fresh verifier, pre-release verifier plus panel, highest rung applies, ladder changes checked under the base-branch ladder) and the CHANGELOG.md plus CONTRIBUTING.md release procedure, after two verify panels and a significant-rung re-check (all findings fixed); merged as #8. |
| b13 | 2026-11-18 | Operator approved raising the mao-reviewer turn cap from ~30 to ~50 after a fresh-verifier PASS (three-file diff, cap line readable by mao-setup, no stale 30 left); closes #11. |
| b14 | 2026-11-18 | Operator approved the pre-commit hooks (gitleaks, whitespace/YAML hygiene, doc line limits, absolute-home-path guard) after a fresh-verifier PASS by execution in a scratch repo (limits, guard, secrets and real blocked commits). |
| b15 | 2026-11-28 | Operator approved chimera as an optional mao-setup dependency after a fresh-verifier PASS on all 7 criteria (setup row matches the other skill rows and the upstream skills/chimera path exists, README table, flow-map label and stamp, CHANGELOG under [Unreleased], pre-commit and portability checks). |
| b08 | 2026-11-28 | Portable, harness-agnostic core merged in PR #1 (791db8d, 2026-10-26) and released as v0.1.0; it has been the installed core since. |
| b09 | 2026-11-28 | flow-map optional dependency merged in PR #4 (ea83b50, 2026-11-04) and released in v0.2.0. |
| b10 | 2026-11-28 | Outsider-ready docs (README revamp, flow-map.md, CONTRIBUTING and templates) merged in PRs #5 and #6 (2026-11-04) and released in v0.2.0. |
| b17 | 2026-11-28 | Operator approved the lesk branch model in CONTRIBUTING (Branches) and the b08–b10 close-out after a fresh-verifier PASS on all 7 criteria; GitHub branch auto-delete is off and only main and lesk are on the remote. |
| b16 | 2026-11-28 | Superseded, not delivered: the operator chose not to put a rule for the opt-in `chimera` skill into the global core/AGENTS.md; the skill itself plus the existing delegation rules (isolated worktrees, fresh reviewer, commit only on request) cover it. |
| b18 | 2026-11-28 | Operator approved the mao-setup fixes from the b15 dry run after four reviewer rounds (all findings applied) and a final fresh-verifier PASS: checks, dry-run cases, the instructions-file check on a live install (not hand-edited), ownership keeps every shared copy, and uninstall keeps content above the header. |
| b19 | 2026-11-29 | Operator approved quoting the second-brain-interface SKILL.md description (frontmatter now valid YAML, wording unchanged) after a fresh-verifier PASS on all 7 criteria (only 3 files changed, all core/skills frontmatters parse, the old header fails the same check, pre-commit clean); ledger line written by the main agent at the operator's request. |
