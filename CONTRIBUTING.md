# Contributing

## How to propose a change

1. For anything beyond a small fix, open an issue first and describe the problem.
2. Then open a pull request against `main` (maintainers from the single development branch, see Branches; contributors without push access from their fork). Every change lands through a pull request.

## Branches

Work happens on feature branches, which stay local. They merge into a single development branch (`dev`); only `dev` is pushed and opened as a pull request against `main`. GitHub does not delete it after a merge (automatic deletion of head branches is off).

## Rules a change must keep

Every change keeps the rules in [AGENTS.md](AGENTS.md) and the portability boundary in [docs/policies.md](docs/policies.md#portability-boundary). Changes that alter the flow follow the update rule at the end of [flow-map.md](flow-map.md).

## Git hooks

This repo uses [pre-commit](https://pre-commit.com), which must be installed; then run `pre-commit install` once per clone; it installs both the commit and the push hooks. The commit hooks scan for secrets, fix whitespace and YAML hygiene, enforce the line limits in [AGENTS.md](AGENTS.md), and reject absolute home paths and `.env` files. The push hook (`scripts/hooks/pre_push.sh`) checks every commit being pushed (not just the tip, and not your checkout): it rejects `.env` files and absolute home paths (including symlink targets and binary files), and re-runs the line limits. Run the commit hooks on everything with `pre-commit run --all-files`, and never bypass any hook with `--no-verify`.

## Working on this repo

Maintainers track work in `stages/` and `docs/megaplan/`; contributors can ignore both.

## Testing a change to `mao-setup`

Point your agent at the `SKILL.md` in your changed checkout and ask for a dry run. Check that the plan's repo path is that checkout: an existing install may point it at an older clone (setup prefers the repo path in `~/.config/mao/installed.json`). Paste the plan into the pull request, with local paths redacted.

## Releasing

Versions follow SemVer: patch for fixes and wording; minor for a new skill, optional dependency, stage or setup behavior; major for breaking changes to role names, the setup manifest or the install layout.

1. In a pull request, move the `[Unreleased]` entries in `CHANGELOG.md` under `## [X.Y.Z] - YYYY-MM-DD` and update the compare links.
2. Run the pre-release verification from the verification ladder (global instructions, Delegation step 8) on that pull request while it is up to date with `main`, and merge only after it passes with no open BLOCKER or SHOULD-FIX finding (for example a PASS or PASS WITH NOTES verdict). If any change other than recording the verdict lands on the pull request or on `main` after the check, run it again, so the tagged tree is the checked tree plus, at most, the recorded verdict.
3. Only with the operator's approval, which covers this step and the next: after the pull request merges, tag the merge commit on `main` as `vX.Y.Z` and push the tag.
4. Create the GitHub release with that version's changelog section as its notes: `gh release create vX.Y.Z --verify-tag --title "vX.Y.Z — <summary>" --notes-file <section>`. `--verify-tag` stops the release if the tag from step 3 is not on the remote.
