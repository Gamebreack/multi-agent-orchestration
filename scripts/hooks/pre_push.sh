#!/usr/bin/env bash
# Pre-push checks on every COMMIT BEING PUSHED, never the checkout (staged or uncommitted
# changes cannot hide anything). Per commit: no .env files, no absolute home paths in file
# contents (binary included) or symlink targets, doc line limits. Same home-path pattern as the
# no-absolute-home-path commit hook; no file is exempt (the pattern text does not match itself).
# Commits = tip --not the destination remote's refs (all remotes if unknown) (and not
# PRE_COMMIT_FROM_REF); tip = PRE_COMMIT_TO_REF, else PRE_COMMIT_LOCAL_BRANCH, else HEAD.
# Fails closed on any unexpected error.
# Does not call pre-commit.
set -euo pipefail
# Scan the objects git actually sends: pack transfer ignores refs/replace, so must we.
export GIT_NO_REPLACE_OBJECTS=1

cd "$(git rev-parse --show-toplevel)"
fail=0

REF="${PRE_COMMIT_TO_REF:-${PRE_COMMIT_LOCAL_BRANCH:-HEAD}}"
tip=$(git rev-parse --verify --quiet "$REF^{commit}") || {
  echo "pre-push: cannot resolve '$REF' to a commit" >&2
  exit 1
}
exclude=()
from="${PRE_COMMIT_FROM_REF:-}"
if [ -n "$from" ] && [[ ! "$from" =~ ^0+$ ]] && fsha=$(git rev-parse --verify --quiet "$from^{commit}"); then
  exclude=("^$fsha")
fi
# Skip only what the destination remote already has (PRE_COMMIT_REMOTE_NAME); all remotes if unset.
remotes="--remotes"
[ -n "${PRE_COMMIT_REMOTE_NAME:-}" ] && remotes="--remotes=$PRE_COMMIT_REMOTE_NAME"
commits=$(git rev-list "$tip" "${exclude[@]}" --not "$remotes")
if [ -z "$commits" ]; then
  echo "pre-push: nothing to check (everything is already on a remote)"
  exit 0
fi
echo "pre-push: checking $(wc -l <<<"$commits") commit(s) up to $REF"

scan='
import os, re, subprocess, sys
commit = os.environ["PUSH_SHA"]
short = commit[:10]
pat = re.compile(rb"(?<![A-Za-z0-9._~-])(/home/|/Users/)[A-Za-z0-9._-]+")
env = re.compile(r"(^|/)\.env(\..*)?$")
tree = subprocess.run(["git", "ls-tree", "-r", "-z", "--full-tree", commit],
                      stdout=subprocess.PIPE, check=True).stdout
cat = subprocess.Popen(["git", "cat-file", "--batch"], stdin=subprocess.PIPE, stdout=subprocess.PIPE)
bad = 0
for rec in tree.split(b"\0"):
    if not rec:
        continue
    meta, _, raw = rec.partition(b"\t")
    mode, _, objsha = meta.split(b" ")
    path = raw.decode("utf-8", "replace")
    if env.search(path):
        print("pre-push: %s: .env file: %s" % (short, path), file=sys.stderr)
        bad = 1
    if mode not in (b"100644", b"100755", b"120000"):
        continue  # gitlinks and anything else without blob contents
    cat.stdin.write(objsha + b"\n")
    cat.stdin.flush()
    head = cat.stdout.readline().split()
    if len(head) != 3 or head[1] != b"blob":
        raise SystemExit("pre-push: cat-file failed for " + path)
    data = cat.stdout.read(int(head[2]))
    cat.stdout.read(1)  # trailing newline
    if mode == b"120000":
        if pat.search(data):
            print("pre-push: %s: symlink %s -> %s" % (short, path, data.decode("utf-8", "replace")), file=sys.stderr)
            bad = 1
    else:
        m = pat.search(data)
        if m:
            print("pre-push: %s: absolute home path: %s:%d" % (short, path, data.count(b"\n", 0, m.start()) + 1),
                  file=sys.stderr)
            bad = 1
cat.stdin.close()
if cat.wait() != 0:
    raise SystemExit("pre-push: git cat-file exited non-zero")
sys.exit(bad)
'

for c in $commits; do
  PUSH_SHA="$c" python3 -I -c "$scan" || fail=1
  out=$(scripts/check-doc-length.sh "$c" 2>&1) || {
    fail=1
    sed "s/^/pre-push: ${c:0:10}: /" <<<"$out" >&2
  }
done

exit "$fail"
