#!/usr/bin/env bash
# Pre-push checks over ALL tracked files (the commit hooks only see staged files):
# no tracked .env files, no absolute home paths, doc line limits.
# Same home-path pattern and exclusions as the no-absolute-home-path commit hook.
# Does not call pre-commit. Fails closed on any unexpected error.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"
fail=0

git ls-files -z | python3 -I -c '
import re, sys
bad = [p for p in sys.stdin.buffer.read().split(b"\0") if re.search(rb"(^|/)\.env(\..*)?$", p)]
for p in bad:
    print("pre-push: tracked .env file:", p.decode("utf-8", "replace"), file=sys.stderr)
sys.exit(1 if bad else 0)
' || fail=1

# git grep is a cheap prefilter (exit 1 = no match, >1 = error -> fail closed); python applies
# the full regex, whose lookbehind skips URL paths such as https://host/home/x.
python3 -I -c '
import re, subprocess, sys
pat = re.compile(r"(?<![A-Za-z0-9._~-])(/home/|/Users/)[A-Za-z0-9._-]+")
r = subprocess.run(
    ["git", "grep", "-I", "-z", "-n", "-E", "(/home/|/Users/)[A-Za-z0-9._-]+", "--", ".",
     ":(exclude).pre-commit-config.yaml", ":(exclude)scripts/hooks/pre_push.sh"],
    stdout=subprocess.PIPE)
if r.returncode > 1:
    sys.exit("pre-push: git grep failed (exit %d)" % r.returncode)
bad = 0
# record format with -z -n: path NUL lineno NUL content LF
for m in re.finditer(rb"([^\0]+)\0(\d+)\0([^\n]*)\n", r.stdout):
    if pat.search(m.group(3).decode("utf-8", "replace")):
        print("pre-push: absolute home path:", m.group(1).decode("utf-8", "replace") + ":" + m.group(2).decode(),
              file=sys.stderr)
        bad = 1
sys.exit(bad)
' || fail=1

scripts/check-doc-length.sh || fail=1

exit "$fail"
