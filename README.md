# findings

**Your AI assistant notices things while it works on something else. findings
makes it say so — once, at the end of the reply — and keeps every one of them
until you decide.**

A bug in a file it only read. A config that does not do what it claims. A
production alert that has been firing for a week. An assistant mentions these in
passing — "a separate task, if needed" — in the middle of a long reply, and the
finding is gone by the next screen. On a long task, half of what it found is
never seen.

findings fixes that in three moves: a rule that tells the assistant where to put
a finding, a hook that holds it to that rule, and a ledger that keeps every
finding until you say fix, park or skip.

Claude Code · Codex · Opencode. Tested on Linux; macOS should work and is untested.
Windows: [manual install](README.WIN.md).

[Русская версия](README.RU.md) · [Changelog](CHANGELOG.md)

---

## What it looks like

A reply ends with the section — only the defects new in this reply:

```markdown
Done: the migration runs, tests pass.

## Found along the way

`/srv/app` — this project:
1. F12: [related] `/srv/app/db/migrate.py:88` — the rollback skips the index it created — read the down() method. Fix?
2. F14: [urgent][unrelated] prod: `KubernetesHPAScalingAbility` firing for 7 days — unverified. Fix?

`/srv/infra`:
3. F13: [unrelated] `/srv/infra/alerts/coredns.yaml` — 8 rules never deployed: the directory is missing from alert_rule_dirs. Fix?

Decide in one line: /findings fix F12 · park F13 · skip F14
fix — fix now · park — defer · skip — decline · done — already fixed · open — reopen
```

Each item opens with its ledger id, so the answer needs no lookup. Items from
more than one project are grouped by project. A finding with no path, like the
alert, goes to the project of the session's directory.

The next reply does not repeat them. They are in the ledger:

```
$ findings list --all
findings: /srv/app
  F14 [urgent][unrelated] prod: `KubernetesHPAScalingAbility` firing for 7 days — unverified.  — 2026-10-01
  F12 [related] `/srv/app/db/migrate.py:88` — the rollback skips the index it created …  — 2026-10-01

findings: /srv/infra
  F13 [unrelated] `/srv/infra/alerts/coredns.yaml` — 8 rules never deployed …  — 2026-10-01
```

You answer in one line, in chat or with the command:

```
/findings fix F12 · park F13 · skip F14
findings park F13 F14        # the same from a terminal, no assistant needed
```

## When findings are shown

| Moment | What the reply shows |
|---|---|
| a defect is found | the section, with that defect — once |
| the next replies | nothing about it |
| `[urgent]` — a leaked secret, data loss, a production outage | repeated in every reply until you decide |
| the task is closed (commit, push, "done"), before notes or a handoff | the digest: everything open and parked for the project |
| you ask — `/findings`, "show findings" | the digest, a recommendation per item, a ready answer line |

### This session, or the whole project

`/findings` shows what **this session** found — the summary of the task in
hand, whatever project each finding was filed under — and one line for the
rest:

```
findings: /srv/app
  F12 [related] `/srv/app/db/migrate.py:88` — the rollback skips the index it created …

+3 open in /srv/app from other sessions — findings list --scope project; fix them after /clear, /compact or in a new session
```

A directory where unrelated tasks run side by side stays readable, and nothing
undecided disappears: the last line counts it. `/findings project` lists the
whole project, `/findings all` every project.

Both split the list in two: `this session — fix here:` and `other sessions`.
Fix a finding from another session after `/clear` or `/compact`, or in a new
session. The current context holds none of its investigation, and a fix in a
long session re-reads that whole context on every call.

The session id comes from `$CLAUDE_CODE_SESSION_ID` in Claude Code. Codex and
Opencode put none in the shell, so the prompt hook hands it to the model, which
passes `--session <id>`. A shell with no id at all gets the whole project and
a line saying so.

`park` keeps a finding out of the chat and in the ledger. `skip` declines it.
`fix` turns it into work; it is marked `done` once the fix is verified. A finding
that comes back after `done` is recorded again — that is a regression.

### From a terminal: which session found it

Run `findings sessions` in a terminal, not in the assistant. In a long session
the assistant reads every line of its output again on each later call. The
command groups the open findings by the session that found them, newest first.
The ledger does not keep the IDE, the directory of the session, its title or its
last activity. The command reads them from the IDE's own files. The first line
of the output says what is listed, and every finding row ends with its status:
`(open)`, `(park)`, `(skip)` or `(done)`. By default only open ones are listed;
`--status any` lists all.

```
$ findings sessions
findings by session — status open, all IDEs, every project, newest session first — other statuses: --status open,park | any

claude  3f2a9c1e-5b7d-4e2a-9c1f-8a6b2d4e0f13  /srv/app  last 2026-10-19 10:31 (3m ago)
  title:  Migration rollback
  F12 [related] `/srv/app/db/migrate.py:88` — the rollback skips the index it created … (open)  — 2026-10-19
  resume: cd /srv/app && claude --resume 3f2a9c1e-5b7d-4e2a-9c1f-8a6b2d4e0f13
  fresh:  cd /srv/app && claude -- "$(findings brief F12)"
```

`resume` returns to that session. `fresh` starts a new session in the project of
the finding, with `findings brief` as the prompt. The brief gives the text of
each finding, its project and the session it came from. It also gives the task:
check that the defect is still there, fix it, verify the fix, run
`findings done`.

The commands differ by IDE:

| IDE | `resume` | `fresh` |
|---|---|---|
| Claude Code | `claude --resume ID` | `claude -- "$(findings brief F12)"` |
| Codex | `codex resume ID` | `codex -- "$(findings brief F12)"` |
| opencode | `opencode --session ID` | `opencode --prompt "$(findings brief F12)"` |

On Windows the lines are for PowerShell 5.1 and 7:
`Set-Location 'DIR'; claude '--' (findings brief F12 | Out-String)`. This form has
not been run on real Windows yet.

When a transcript is gone, there is no `resume` line. The `fresh` line stays: the
IDE is known from the shape of the session id.

```bash
findings sessions                    # all three IDEs
findings sessions --ide claude       # Claude Code sessions only
findings sessions --ide codex        # Codex sessions only
findings sessions --ide opencode     # opencode sessions only
findings sessions --scope project    # the findings of this project only
```

In a terminal, `sessions`, `list` and the help use the same colours everywhere:

| Colour | What |
|---|---|
| bright green | `last …`, a session id |
| cyan | `[related]`, the IDE (`claude session`) |
| bright yellow | `cwd …`, the directory of a session |
| yellow | `[unrelated]` |
| bold bright red | `[urgent]` |
| bold yellow, bright cyan, dim | in the help: headings, commands, `# notes` |

Output read by an assistant, a hook or `$(findings brief …)` has no colour.
`NO_COLOR=1` turns colour off; `FINDINGS_COLOR=always` keeps it in a pipe, for
`less -R`.

## Where a finding is kept

In one file on your machine: `~/.local/state/findings/ledger.jsonl`. Nothing is
written into any repository. Every finding in that file carries a `project`
label, and the label is what `/findings` filters on:

```json
{"op": "add", "id": 13, "project": "/srv/infra", "cwd": "/srv/app", "where": "/srv/infra/alerts/coredns.yaml", "tags": ["unrelated"], "text": "…"}
```

The label is the git repository the finding's path points at. A defect in
`/srv/infra/…` found while working in `/srv/app` is labelled `/srv/infra`: the
next time you work in `/srv/infra`, the last line of `/findings` counts it and
`/findings project` lists it. A finding with no path, or with a path outside any git repository,
gets the repository of the session's directory; a session directory outside
git is its own label. `/findings all` shows the whole file, grouped by label.

Listing goes the other way. In a git repository, `findings list` shows the
findings labelled with that repository. Outside git it walks up from the current
directory and stops at the first directory that is a label in the ledger. So
`findings list` in `/srv/notes/doc` shows what is labelled `/srv/notes`. To
list another project, name its path: `findings list /srv/infra`.

## Install

```bash
git clone https://github.com/vadbosh/findings
cd findings
./install.sh --dry-run    # what it would write
./install.sh
```

Then restart the assistant: hooks, rules and plugins are read at start-up.

It installs into every assistant it finds (`~/.claude`, `~/.codex`,
`~/.config/opencode`). `--ide claude` limits it to one, `--no-rule` skips the
rule file. Re-running changes nothing; a file it would overwrite with different
content is backed up to `~/.local/state/findings/backups/` first.

Needs python 3.8+ and, for filing by repository, git. No packages.

### Tab completion in bash

`./install.sh` puts it into `~/.local/share/bash-completion/completions/findings`.
In a new shell, Tab after `findings` offers:

| After | Tab offers |
|---|---|
| `findings` | the commands; `-` gives `--help`, `-h` |
| `done`, `skip`, `park`, `fix`, `brief` | the ids of this project's open findings, by number |
| `open` | the ids of its parked, skipped and done findings |
| `-` after any command | every option of that command |
| `--ide`, `--status`, `--scope` | their values |
| `--session` | the session ids, newest first |
| `-p`, or a path after `list` and `sessions` | directories and the projects the ledger knows |

Where the project of the current directory has no findings, Tab offers all ids.
Without the bash-completion package, add
`source ~/.local/share/bash-completion/completions/findings` to `~/.bashrc`.
There is no completion for PowerShell.

## Usage

In the assistant:

```bash
/findings                    # this session's findings (Claude Code, Opencode)
/findings project            # the whole project
/findings all                # every project
/findings fix 3,5            # take them on as the task; ids like 3, F3, 4-9, 3,5
/findings skip F80 fix F85   # several decisions in one line; also with " · "
```

Codex has no user slash commands, so the same command is a skill there:
`$findings`, `$findings fix F12`. It is built from `commands/findings.md` by
`lib/skill.sh`, and the tests fail when the two differ.

In a terminal, with no assistant and no tokens spent:

```bash
findings list                        # the open findings of this project
findings list /srv/app --long        # another project, with the session and directory of each
findings sessions --ide claude       # the open findings by session; also codex, opencode
findings brief F12                   # what F12 is
findings done F12                    # decide; also skip, park, open
findings skip --session 50af0012     # every open finding of that session; asks first
findings fix F12                     # print the command that opens an IDE on F12
findings count                       # one line, for prompts and status bars
findings -h                          # one page of commands
findings help sessions               # one command in full, with examples
```

`findings fix F12` in a terminal changes no status. It prints the line that
starts an IDE in the project of the finding, with the brief as the prompt:
`cd /srv/app && claude -- "$(findings brief F12)"`.

## How it is wired

| | Claude Code | Codex | Opencode |
|---|---|---|---|
| the rule — where a finding goes, when the digest is shown | `~/.claude/rules/` | `~/.codex/memories/` + `@` line in `AGENTS.md` | `instructions/` + `opencode.json` |
| record the reply's section in the ledger | Stop hook | Stop hook | plugin: `session.execution.succeeded` in opencode 2, `session.idle` in 1 |
| catch a finding buried in the body | Stop hook | Stop hook | — |
| tell the model what is open and urgent | UserPromptSubmit hook | UserPromptSubmit hook | plugin: the `context` hook in opencode 2, the system prompt in 1 |
| `/findings` | ✓ | `$findings`, skill in `~/.codex/skills/` | ✓ |

**Catching a buried finding.** `found-defects-guard` reads the finished reply.
A phrase that defers a defect — "separate task", "also noticed", "out of scope",
"отдельная задача", "попутно нашёл" — in the body, outside code, quotes and the
proposals section, continues the turn once and asks for the section alone, not
the whole reply again. Replaying every Claude Code reply on the author's
machine on 2026-10-03 showed that the hook would have fired on 53 of 3236
(1.6%). Read one by one, about seven in ten of those were a real deferred
finding. The rest were a debugging step ("found why the commands failed") or a
proposal ("keep layer 3 as a separate task"). A false positive costs a
three-line notice — Claude Code shows the hook's reason under "Stop hook
error" — and one line from the model: `(found-defects-guard: false positive)`. A defect reported
as found and fixed ("нашёл и исправил", "found and fixed") defers nothing and
does not fire it. Opencode cannot block the end of a turn, so there the rule is
the only guard.

**Telling the model.** Before each prompt, `findings-hook` gives the model the
ids that the next new findings will get: `open them with F722, F723, F724`.
These ids are held for that session, and the unused ones are named again at the
next prompt, so gaps in the numbering are normal.
If the project or the session has open findings, the hook adds more: the
open, urgent and parked counts, each urgent finding, and the session id.
Parked findings do not count as open. A project without open findings gets the
line with the ids only.

## Files

```
bin/findings              the ledger CLI
bin/findings.cmd          the same on Windows
bin/findings-completion.bash   Tab completion for bash
bin/findings-hook         UserPromptSubmit hook
bin/found-defects-guard   Stop hook
plugins/opencode/findings.ts
rules/found-defects-last.md
commands/findings.md
skills/findings/SKILL.md  the same command for Codex, built by lib/skill.sh
lib/wire.py               edits settings.json, hooks.json, opencode.json, AGENTS.md
```

The ledger is one JSONL file, `~/.local/state/findings/ledger.jsonl`
(`$FINDINGS_DIR` or `$XDG_STATE_HOME` move it). New findings and decisions are
appended; ids are global — F7 means one finding whatever the project, and an id
is never handed out twice. Concurrent sessions take turns on a lock file
(`flock`; `msvcrt` on Windows).

**The id is in the chat from the start.** The model opens each item with an id
that the prompt hook gave it: `1. F60: [related] …`. No command is needed. A
section with more than three items needs more ids, so the model runs
`findings reserve N` for it. The Stop hook records the item under that id, so
the reader can answer `/findings fix F60` without looking anything up.

An item may carry an id that belongs to another session. Then it gets the next
free one, and a line under the reply shows it. A decision on a finding of
another session prints a `note:` line with its project and text. The exception is an id that the
ledger already holds for the same place. Such an item repeats that finding, as
a digest does, and nothing new is recorded.

The model does not always do it. An item can come without its id, or the ready
answer can name an id from another session. The hook then records the items
anyway and shows, under the reply, which number each item got and a ready
answer with those numbers. The section is not printed a second time. Each line
carries the file name and the first words of what is wrong, because several
findings can sit in one file:

```
findings recorded:
  1. F76  agent-history:152 — на этой машине у opencode не работает ни одна…
  2. F45  matroluxe.com.conf — в <Directory /var/www/matroluxe/> указано Options…  (already recorded: skip)
```

The same goes for the two lines every section ends with — the ready answer
and the `fix · park · skip · done · open` mini-help. When a section lacks
them, the hook shows them, with that section's ids.

Claude Code shows it; Codex accepts the same field (`systemMessage`); the
Opencode plugin has no way to show it.

**It does not grow without bound.** Once it passes 1 MiB it compacts itself:
one record per finding at its current status, and `done` findings older than
30 days move to `archive.jsonl` next to it. `skip` stays, because that is what
keeps a declined finding from coming back. Measured on 10 000 findings: 6.1 MiB
became 2.1 MiB, and the prompt hook went from 433 ms to 188 ms.

```bash
findings compact            # now, instead of waiting for 1 MiB
findings list --archive     # what went to the archive (--all: every project)
```

The previous ledger is kept as `ledger.jsonl.prev`. Tuning:
`FINDINGS_COMPACT_BYTES` (default 1048576), `FINDINGS_ARCHIVE_DAYS` (default 30).

Switches, the same in all three assistants: `FOUND_DEFECTS_GUARD=off` turns
off the check for buried findings and still records the section;
`FINDINGS_RECORD=off` stops recording.

## Tests

```bash
bash tests/test_findings.sh            # the ledger: parsing, routing, dedupe, statuses
bash tests/test_found_defects_guard.sh # the guard's decisions
bash tests/test_install.sh             # install, re-install, uninstall, in a temporary HOME
```

None of them touch the real configuration or the real ledger.

## Uninstall

```bash
./uninstall.sh --dry-run
./uninstall.sh
```

Removes the hooks, the plugin, the rule, the command, the CLI and the Tab
completion. The ledger stays: it is your data.

## License

MIT
