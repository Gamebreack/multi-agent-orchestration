# Security policy

## Contents

| Question | Answer |
|---|---|
| Which versions get fixes? | [Supported versions](#supported-versions) |
| Where do I report? | [How to report](#how-to-report) |
| When will I hear back, and how is it fixed? | [What to expect](#what-to-expect) |

## Supported versions

Only the latest minor release gets fixes.

| Version | Supported |
|---|---|
| 0.2.x | yes |
| < 0.2 | no |

## How to report

1. Open a private report on [Gamebreack/multi-agent-orchestration](https://github.com/Gamebreack/multi-agent-orchestration/security/advisories/new): **Security → Report a vulnerability**.
2. Include the release version, the host you ran it in, the steps or inputs that trigger the problem (with secrets and private paths redacted), and what happened.

> Do not describe a security problem in a public issue or pull request.

## What to expect

1. An acknowledgement within 7 days.
2. A patch release with the fix.
3. Credit in the changelog, unless you ask otherwise.

## What counts

MAO is plain Markdown instructions (`core/`) and repository guard scripts (`scripts/`). The instructions run only through the agent and harness that load them, so a security issue is wording or a script flaw that leads a compliant agent to an unsafe action.

| Counts: report privately | Does not count: use the normal channel |
|---|---|
| Guidance that makes the agent leak secrets, credentials, or private paths | An ordinary bug with no security effect: use the [bug issue](https://github.com/Gamebreack/multi-agent-orchestration/issues/new?template=bug.md) |
| Guidance that makes `mao-setup` overwrite or delete files without backup/approval | A suggestion: use the [idea issue](https://github.com/Gamebreack/multi-agent-orchestration/issues/new?template=idea.md) |
| Guidance that widens a role's authority beyond its charter or skips verification | A host, harness, or model behaving badly: see [Out of scope](#out-of-scope) |
| A bypass in `scripts/hooks/pre_push.sh` or `scripts/check-doc-length.sh` | |

## Out of scope

Vulnerabilities in a host, harness, or model. Report those to the relevant vendor.
