# Contributing

Thanks for helping. This guide takes you from a clone to a pull request. The rules in [AGENTS.md](AGENTS.md) and the portability boundary in [docs/policies.md](docs/policies.md#portability-boundary) apply to every change and are not repeated here.

## Where to go

| You want to… | Go to |
|---|---|
| Report a bug | [Bug issue](https://github.com/Gamebreack/multi-agent-orchestration/issues/new?template=bug.md) |
| Suggest an improvement | [Idea issue](https://github.com/Gamebreack/multi-agent-orchestration/issues/new?template=idea.md) |
| Report a security problem | [SECURITY.md](SECURITY.md), privately, never as a public issue |
| See what changed | [CHANGELOG.md](CHANGELOG.md) |

## Quick start

| Step | Command or action |
|---|---|
| 1. Get the code | Maintainers: `git clone https://github.com/Gamebreack/multi-agent-orchestration.git`. Outside contributors: fork first, then `git clone https://github.com/<your-account>/multi-agent-orchestration.git` |
| 2. Install the hooks (once per clone) | `cd multi-agent-orchestration`, then `pre-commit install` (needs [pre-commit](https://pre-commit.com)) |
| 3. Make the change | on a local feature branch |
| 4. Run the checks | the [required checks](#required-checks) |
| 5. Propose it | for anything beyond a small fix, open an issue first; then open a pull request against `main` (maintainers from `dev`, contributors from their fork) |

## Required checks

Run locally before opening a pull request (CI runs `scripts/check-doc-length.sh` plus a full-history `gitleaks git --no-banner --redact` scan).

```bash
scripts/check-doc-length.sh
pre-commit run --all-files
```

## How a change flows

The diagram shows the maintainer path. Solid lines are every change; the dashed box is a release. GitHub does not auto-delete the development branch after merge.

```mermaid
%%{init: {"theme":"base","themeVariables":{"fontFamily":"system-ui, -apple-system, Segoe UI, sans-serif","fontSize":"15px","primaryTextColor":"#1b221e","lineColor":"#8a968f","clusterBkg":"transparent","clusterBorder":"#b7c0ba","titleColor":"#5d6962","edgeLabelBackground":"#ffffff"},"flowchart":{"curve":"basis","nodeSpacing":22,"rankSpacing":30,"padding":14,"htmlLabels":true}}}%%
flowchart LR
    F["<b>Feature branch</b><br/>local only"]
    H["<b>Commit hooks</b><br/>secrets, limits, guards"]
    D["<b>dev</b><br/>the one pushed branch"]
    P["<b>Pull request</b><br/>CI + review"]
    M["<b>main</b>"]
    R["<b>Release</b><br/>tag + GitHub release"]

    F --> H
    H -->|"merge"| D
    D -->|"push hook, PR"| P
    P -->|"merge"| M
    M -.->|"when releasing"| R

    classDef p1 fill:#dbe8f6,stroke:#4a7fb5,color:#1b221e
    classDef p2 fill:#fbefd2,stroke:#c3962c,color:#1b221e
    classDef p3 fill:#d8eee2,stroke:#3f8f68,color:#1b221e
    classDef side fill:#f5f6f5,stroke:#a9b4ad,color:#5d6962,stroke-dasharray:4 3
    class F,H p1
    class D,P p2
    class M p3
    class R side
    linkStyle 4 stroke:#8a968f,stroke-width:1.5px,stroke-dasharray:2 3
```

**Branches:** work happens on local feature branches, which merge into a single development branch (`dev`); only `dev` is pushed and PRed to `main`. Outside contributors open PRs from a fork.

## Before you open a pull request

- [ ] All [required checks](#required-checks) pass
- [ ] `pre-commit run --all-files` passes, without bypassing hooks ([hard rules](AGENTS.md#hard-rules))
- [ ] `CHANGELOG.md` has an entry under `[Unreleased]`, or the change is not user-facing
- [ ] Changes that alter the flow follow the update rule in [flow-map.md](flow-map.md)

## What the hooks check

Hooks run on commit and on push. Fix what they report; never use `--no-verify`.

| Hook | When | What it does |
|---|---|---|
| Secret scan (gitleaks) | commit | blocks credentials and tokens |
| `.env` guard | commit | rejects `.env` files and `.env` symlinks |
| Hygiene | commit | trailing whitespace, end of file, YAML, merge markers, large files |
| Line limits | commit | doc line limits (see [AGENTS.md](AGENTS.md#hard-rules)) |
| Portability guard | commit | blocks absolute home paths |
| `scripts/hooks/pre_push.sh` | push | scans every pushed commit for `.env` files, absolute home paths (including symlink targets and binary blobs), and doc line limits |

## Working on this repo

Maintainers track work in `stages/` and `docs/megaplan/`; contributors can ignore both.

## Testing a change to `mao-setup`

Point your agent at the `SKILL.md` in your changed checkout and ask for a dry run. Check that the plan's repo path is that checkout: an existing install may point it at an older clone (setup prefers the repo path in `~/.config/mao/installed.json`). Paste the plan into the pull request, with local paths redacted.

## Versioning and releasing

Versions follow SemVer: patch for fixes and wording; minor for a new skill, optional dependency, stage, or setup behavior; major for breaking changes to role names, the setup manifest, or the install layout.

1. In a pull request, move the `[Unreleased]` entries in `CHANGELOG.md` under `## [X.Y.Z] - YYYY-MM-DD`, update the compare links, and update the supported version in `SECURITY.md` on a minor or major release.
2. Run pre-release verification from the verification ladder (`core/AGENTS.md`, Delegation step 8) on that pull request while it is up to date with `main`, and merge only after the verifier passes (`ready`) and the review panel has no open BLOCKER or SHOULD-FIX finding. If any change other than recording the verdict lands afterwards, run it again.
3. Only with the operator's approval, which covers this step and the next: after the pull request merges, create the annotated tag `vX.Y.Z` on the merge commit on `main` and push it.
4. Create the GitHub release with that version's changelog section as its notes: `gh release create vX.Y.Z --verify-tag --title "vX.Y.Z — <summary>" --notes-file <section>`. `--verify-tag` stops the release if the tag from step 3 is not on the remote.
