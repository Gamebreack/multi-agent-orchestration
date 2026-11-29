#!/usr/bin/env bash
# Pre-push checks on the COMMIT BEING PUSHED, never the checkout (staged or uncommitted
# changes cannot hide anything): no .env files, no symlink targets or file contents with
# absolute home paths, doc line limits. Commit = PRE_COMMIT_TO_REF, else
# PRE_COMMIT_LOCAL_BRANCH, else HEAD. Limit: pre-commit passes only the first pushed ref.
# Same home-path pattern and exclusions as the no-absolute-home-path commit hook.
# Does not call pre-commit. Fails closed on any unexpected error.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"
fail=0

REF="${PRE_COMMIT_TO_REF:-${PRE_COMMIT_LOCAL_BRANCH:-HEAD}}"
sha=$(git rev-parse --verify --quiet "$REF^{commit}") || {
  echo "pre-push: cannot resolve '$REF' to a commit" >&2
  exit 1
}
echo "pre-push: checking commit $sha ($REF)"

# One tree pass: .env paths, and the target of every symlink (mode 120000).
# Symlinks are not subject to the file exclusions.
git ls-tree -r -z --full-tree "$sha" | PUSH_SHA="$sha" python3 -I -c '
import os, re, subprocess, sys
pat = re.compile(r"(?<![A-Za-z0-9._~-])(/home/|/Users/)[A-Za-z0-9._-]+")
env = re.compile(r"(^|/)\.env(\..*)?$")
bad = 0
for rec in sys.stdin.buffer.read().split(b"\0"):
    if not rec:
        continue
    meta, _, path = rec.partition(b"\t")
    mode, _, objsha = meta.split(b" ")
    p = path.decode("utf-8", "replace")
    if env.search(p):
        print("pre-push: .env file in pushed commit:", p, file=sys.stderr)
        bad = 1
    if mode == b"120000":
        target = subprocess.run(["git", "cat-file", "blob", objsha.decode()],
                                stdout=subprocess.PIPE, check=True).stdout.decode("utf-8", "replace")
        if pat.search(target):
            print("pre-push: symlink to absolute home path:", p, "->", target, file=sys.stderr)
            bad = 1
sys.exit(bad)
' || fail=1

# git grep is a cheap prefilter (exit 1 = no match, >1 = error -> fail closed); python applies
# the full regex, whose lookbehind skips URL paths such as https://host/home/x.
PUSH_SHA="$sha" python3 -I -c '
import os, re, subprocess, sys
sha = os.environ["PUSH_SHA"]
pat = re.compile(r"(?<![A-Za-z0-9._~-])(/home/|/Users/)[A-Za-z0-9._-]+")
r = subprocess.run(
    ["git", "-c", "color.grep=never", "-c", "color.ui=never",
     "grep", "--no-color", "-I", "-z", "-n", "-E", "(/home/|/Users/)[A-Za-z0-9._-]+", sha, "--", ".",
     ":(exclude).pre-commit-config.yaml", ":(exclude)scripts/hooks/pre_push.sh"],
    stdout=subprocess.PIPE)
if r.returncode > 1:
    sys.exit("pre-push: git grep failed (exit %d)" % r.returncode)
bad = 0
prefix = (sha + ":").encode()
# record format with -z -n on a commit: sha:path NUL lineno NUL content LF
for m in re.finditer(rb"([^\0]+)\0(\d+)\0([^\n]*)\n", r.stdout):
    if pat.search(m.group(3).decode("utf-8", "replace")):
        path = m.group(1)
        if path.startswith(prefix):
            path = path[len(prefix):]
        print("pre-push: absolute home path:", path.decode("utf-8", "replace") + ":" + m.group(2).decode(),
              file=sys.stderr)
        bad = 1
sys.exit(bad)
' || fail=1

scripts/check-doc-length.sh "$sha" || fail=1

exit "$fail"
