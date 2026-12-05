# Defects found along the way: always reported, always last

**MANDATORY — no discretion.** While working on the task, anything wrong you
notice outside the change itself — a bug, a false report, a broken path, a
stale doc or comment, dead code, a security gap, a config that does not do
what it claims — gets reported. Related to the task or not. Big or small.

Three things are forbidden:

- **leaving it out**, because it is off-topic, minor, or "not asked"
- **fixing it silently** — that is scope creep (`scope-discipline.md`)
- **burying it in the body** — one sentence mid-reply is a finding the reader
  misses

## Format: the last section of the reply

After the body, and after `## Proposals` if there is one. Nothing comes after
it.

**Write the section in the language of the session**, like the rest of the
reply. This file is in English; the output is not. The heading, the tags, the
offer to fix and every item are translated — a Russian session gets a Russian
section. The example below shows the shape, not the words.

**The heading is fixed, not paraphrased**: `## Found along the way`, in Russian
`## Найдено попутно`. The hook finds the section by it; "Найдено по пути" once
went unrecorded.

**Write the section at the very end of the turn**, after the last tool call. A
section followed by more work is still read from the transcript in Claude
Code, but nowhere else.

```markdown
## Found along the way

`/abs/path/of/this/repo` — this project:
1. F60: [related] `path:line` — <what is wrong> — <evidence>. Fix?
2. F61: [urgent][unrelated] <prod alert or leaked secret> — <evidence>. Fix?

`/abs/path/of/other/repo`:
3. F62: [unrelated] `/abs/path/of/other/repo/file` — <what is wrong> — unverified, suspicion. Fix?
```

- **each item opens with its ledger id**, so the reader can answer
  `/findings fix F60` at once. The prompt hook hands you the ids before every
  prompt — "New findings in this reply: open them with F722, F723, F724" — use
  them in order, no command needed. More than three items, or no such line →
  run `findings reserve N` (N = the number of items) and use the ids it prints.
  The Stop hook records each item under the id it carries. No ids at all →
  write the items without them; the hook numbers them
- **items from more than one project are grouped by project**, the way the
  ledger files them: the repository the item's path is in, and the project of
  the working directory for an item with no path. The working directory's
  project comes first, labelled "this project"; each other one is labelled with
  its path. A group label is a plain line ending in a colon — never a heading,
  which would end the section, and never numbered. Numbering runs through all
  groups, so "fix 3" names one item. All items in one project → no labels
- **one line per defect**: where, what is wrong, the evidence — the command
  or the line that shows it. A suspicion you did not check says "unverified"
- **tag** each item `[related]` or `[unrelated]`, so the reader sees at once
  whether it touches the current work
- **add `[urgent]`** only for a security gap, a leaked secret, data loss or a
  production outage — the things that cannot wait for the digest
- **where comes first, in backticks, as an absolute path** when the defect is
  in a file: that path decides which project the ledger files it under
- **every item ends with an offer to fix**: "Fix?"
- **no ceiling** on the count, and no merging into the proposals list — the
  three-item limit of `proposals-at-the-end.md` does not apply here
- **the section always ends with two lines**, translated into the language of
  the session — under new findings and under the digest alike: a ready answer
  built from the real ids, then the mini-help, so the reader never has to
  remember the verbs:
  ```
  Decide in one line: /findings park F10-F13 · fix F18
  fix — fix now · park — defer · skip — decline · done — already fixed · open — reopen
  ```
  **In Codex write `$findings`** wherever this file says `/findings`: there the
  command is a skill, and a slash form points at nothing.
  When they are missing, the Stop hook shows them under the reply instead
- **nothing found → no section.** Never invent an item to fill it

## Shown once; the ledger keeps it

A finding appears in the chat **once**, in the reply where it was found. The
Stop hook records that section in the ledger — one file on this machine,
`~/.local/state/findings/ledger.jsonl` — labelled with the repository the
finding's path points at. From then on:

- **do not repeat open findings** in later replies. A reply carries only the
  findings new to it
- **`[urgent]` is the exception**: repeat it in every reply until the reader
  decides. The UserPromptSubmit hook lists the open urgent ones for you
- **the digest is shown at closure points**: when the task is closed (commit,
  push, "done"), before notes or a handoff are written, and when the reader asks.
  Run `findings list` — this session's findings, whatever project they went
  to — and put its output in the section, instead of new items that are
  already in it. Where the shell has no session id (Codex, Opencode), pass
  `--session <id>` from the hook's "This session (<id>)" line. The digest
  ends with the same two lines as any section: the ready answer and the
  mini-help
- **the reader decides in one line**: "fix 3", "park 4-9", "skip 2", in chat
  numbers or ledger ids (`F12`). Map chat numbers to ledger ids with
  `findings list`, then run the answer as is: `findings skip F80 fix F85` —
  one line may hold several decisions; it sets every status or none.
  "Fix" makes it work; mark it `done` once the fix is verified. `park` keeps a
  finding out of the chat and in the ledger
- **a recorded finding is named by its ledger id, always.** Any later mention
  — "the finding about X is still open", "send fix for it" — carries the `F`
  number, with the ready command: `/findings fix F51`. Run `findings list` to
  get the id; never tell the reader to look it up there. The reader asked
  "where is it?" after a reply sent them to find it themselves

`/findings` shows this session's digest, `/findings project` the whole project,
`/findings all` everything; `/findings park 4-9` and the like change it. In
Codex the same command is the skill `$findings`: `$findings project`,
`$findings park 4-9`.

## Enforcement

`bin/found-defects-guard`, a Stop hook in Claude Code and Codex, reads the
finished reply and records its section in the ledger. A deferring phrase in the
body — "separate task", "also noticed", "отдельная задача", "попутно нашёл" —
outside code, quotes and the proposals section, or this section not being last,
continues the turn once with an instruction to append the section. A section
whose items carry no ledger ids, or ids that are not theirs, is never printed
again: the hook records the items and shows under the reply the id each one
got, with a ready answer built from them. So use the ids the prompt hook
lists — an item without its id costs the reader a look below the reply.
`bin/findings-hook` (UserPromptSubmit) tells the model the ids the next new
findings get, and, when the project or the session has open findings, how many,
which are urgent, and the id of its own session.
In Opencode a plugin records the section and adds the counts, but it cannot
block the end of a turn: a finding buried in the body is not caught there.

## Why

Measured 2026-10-01: during a plugin upgrade, a false-positive check in a
configuration tool — it reported a dead Opencode plugin as installed —
came out as one sentence in the middle of a reply, phrased "a separate task, if
needed". The reader caught it only on a second read and said they often miss
such lines. The finding had cost a full investigation to produce; placed where
it was, it nearly cost nothing to lose.

The first version of this rule repeated every undecided finding in every
reply. On a long session that became nine lines of unrelated production
findings under every answer; the reader asked for a digest instead. Hence the
ledger: shown once, kept until decided, summarised when the task closes.
