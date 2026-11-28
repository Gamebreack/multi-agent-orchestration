# Manifest and uninstall

Reference for `mao-setup`. Manifest: `~/.config/mao/installed.json`. Append; never rewrite
history; keep every harness's actions.

```json
{
  "version": 1,
  "repo": "<absolute real path of the repo at install time>",
  "updated": "<ISO 8601>",
  "actions": [
    {
      "type": "link | write | edit | run | clone | retire",
      "path": "<absolute path affected>",
      "target": "<link target, for link>",
      "backup": "<backup path of the replaced original, or null>",
      "sha256": "<hash of the content written, for write/edit>",
      "source": "<repo git short sha the content came from, for generated files>",
      "harness": "<name of the harness that created it>",
      "harness_version": "<optional: harness version at the time of the action, e.g. 1.4.2>",
      "dependents": ["<name of every harness relying on it, the creating harness included>"],
      "status": "applied | undone | skipped",
      "undo": "<how to reverse: remove link, restore backup, npm rm -g <pkg>, ...>",
      "note": "<optional: skip reason, manifest backup path, ...>",
      "time": "<ISO 8601>"
    }
  ]
}
```

Action names are the same in the plan, the manifest and uninstall. `run` covers package
installs and `npx skills add`; record what changed so it can be undone.

**Harness names.** The name is the harness's CLI name, lowercase; `harness` and `dependents`
hold bare names, the version goes in `harness_version`. A string matches the current
harness when, after removing one trailing version token (separated by a space or `@`,
starting with a digit, or `v` and a digit), it equals the name exactly. Install appends a
name only if no string already matches; past entries are not rewritten.

**Ownership.** A skill copy is manifest-owned when an action with `status` `applied` has
that copy as its `path` and its `dependents` hold only this harness (matching rule above).
Removing an owned copy sets that action's `status` to `undone`. A copy in this harness's own
skills directory is not replaceable if a manifest action for it lists another harness in
`dependents`.

**Instructions-file check.** In a generated file or stub the generated region runs from the
header line to the end (a stub written without a header: from its import line); content
above it is user content, left untouched. The core part is
between the header and the Local heading. A generated file counts as hand-edited (re-run)
or altered (uninstall) when its core part differs from `core/AGENTS.md` at the commit in
the `source` of the newest `applied` `write`/`edit` action for that path (run
`git show <source>:core/AGENTS.md` in `<repo>`), ignoring leading and trailing blank lines
and a trailing newline. A stub is hand-edited or altered when its import of
`<repo>/core/AGENTS.md` is missing or changed; no hash. Only if the commit is unavailable
for a generated file, compare the recorded `sha256`; it covers the whole file including the
Local section, so a mismatch is reported as "unverifiable, possibly only Local drift",
flagged and kept by default. The Local section and content above the region never count.
On uninstall, only the generated region is removed and content above it is kept; if
nothing remains but whitespace, the file is removed or its pre-install backup restored as
before.

**Backup.** Once per run (install or uninstall), before the first write to the manifest, if
it exists, copy it to the backups directory. Record that path in the `note` of the first
action appended this run, or in the report if none is appended.

## Already correct

A skill with the same name and same resolved target, or content already as planned, is
skipped. If it is a manifest action, append the current harness to its `dependents` (unless
a string already matches); status stays `applied`; never create a duplicate action. If it
is not a manifest action, record one `skipped` action (no duplicate `skipped` entry):
type `link`, `path` = the link not created, `target` = the copy the harness already sees,
`undo` = null, reason in `note`. Shared items (skill links in `~/.agents/skills`, npm
packages, vendor clones) can serve several harnesses.

## Uninstall

1. Read the manifest. Missing or empty: report nothing to reverse and stop.
2. Scope: actions whose `harness` or `dependents` match the current harness (rule above);
   `skipped` entries are ignored. Compute the removal of every matching `dependents` string
   (applied in step 4, after approval). An action is reversible when no string naming a
   different harness would remain; otherwise it is kept, naming the dependents. To clean up
   another harness, run mao-setup inside that harness.
3. Build the reverse plan, newest first, and show it in full (dry-run), computing which
   dependents would be removed and which actions would be reversed; write nothing, and
   change no `dependents` or `status` until the user approves. Before each undo, check
   current state: a link or file that no longer matches what was recorded (target,
   `sha256`; instructions files: the check above) was altered since install; flag it and
   default to leaving it.
4. After explicit approval, update `dependents`, then remove links and written files
   (instructions files: only the generated region, per the check above), restore backups,
   run the recorded `undo` for packages and clones. Only reverse what the manifest says MAO
   installed; never remove something that existed before.
5. `retire` actions are not restored unless the user explicitly opts in.
6. Set `status` to `undone` (keep the file) and report what was reversed and what was left.
