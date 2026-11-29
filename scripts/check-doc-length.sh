#!/bin/sh
# Enforces the line limits in AGENTS.md (Hard rules): every CONTEXT.md under
# CONTEXT_LIMIT lines, every other tracked Markdown file under DOC_LIMIT lines.
# Append-only records in EXEMPT are skipped.
# Usage: check-doc-length.sh [COMMIT]
#   no argument: checks the working tree (commit hook).
#   COMMIT: checks that commit's tree, ignoring the checkout (push hook).
CONTEXT_LIMIT=80
DOC_LIMIT=200
EXEMPT="CHANGELOG.md docs/megaplan/done.md"

sha=
if [ $# -ge 1 ]; then
  sha=$(git rev-parse --verify --quiet "$1^{commit}") || {
    echo "check-doc-length: cannot resolve commit: $1" >&2
    exit 1
  }
fi

# The loop runs in a subshell (right side of a pipe), so it reports through
# its output, which is collected here.
if [ -n "$sha" ]; then
  list_files() { git ls-tree -r --name-only "$sha" | grep -E '\.md"?$' || true; }
  # ls-tree quotes non-ASCII names ("é.md"); the trailing quote keeps them in the
  # list so the quoted-name branch below fails closed.
else
  list_files() { git ls-files '*.md'; }
fi

problems=$(list_files | while IFS= read -r f; do
  case " $EXEMPT " in *" $f "*) continue ;; esac
  case "$f" in
    '"'*) echo "$f: name is quoted by git, cannot check it (error)"; continue ;;
  esac
  if [ -n "$sha" ]; then
    git cat-file -e "$sha:$f" 2>/dev/null || { echo "$f: not readable in $sha (error)"; continue; }
  elif [ ! -f "$f" ]; then
    continue # tracked but deleted in the working tree
  fi
  case "$f" in
    CONTEXT.md | */CONTEXT.md) limit=$CONTEXT_LIMIT ;;
    *) limit=$DOC_LIMIT ;;
  esac
  # awk counts a final line without a newline; wc -l would not.
  if [ -n "$sha" ]; then
    lines=$(git cat-file blob "$sha:$f" | awk 'END { print NR }')
  else
    lines=$(awk 'END { print NR }' < "$f")
  fi
  if [ -z "$lines" ]; then
    echo "$f: cannot read in ${sha:-working tree} (error)"
  elif [ "$lines" -ge "$limit" ]; then
    echo "$f: $lines lines (must be under $limit)"
  fi
done)

if [ -n "$problems" ]; then
  echo "$problems"
  exit 1
fi
exit 0
