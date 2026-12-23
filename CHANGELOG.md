# Changelog

## 0.12.13 — 2026-12-23

- **The rule no longer tells how its first version worked.** The last paragraph
  of `rules/found-defects-last.md` described behaviour that was replaced before
  0.1.0. The model reads the rule in every session and follows the current text
  only; the history stays here and in git.

## 0.12.12 — 2026-12-21

- **Two sessions open at once no longer get the same ids.** The prompt hook
  named the next free ids to every session. When two sessions found something,
  the second got other ids, but its chat still showed the first ones. Then
  `findings done F819 F820`, typed from that chat, named two findings of
  another project (F824). The hook now reserves three ids for each session and
  names the unused ones again at the next prompt. A session leaves at most
  three unused numbers, so gaps in the numbering are normal.
- **A decision on a finding of another session says so.** `findings fix`,
  `done`, `park`, `skip` and `open` print
  `note: F819 was found by another session — <project>: <what is wrong>`.
  The decision still applies. Without a session id, as in a plain terminal,
  there is no note.

## 0.12.11 — 2026-12-15

- **The line under the reply says what is wrong, not only the qualifier.** An
  item written as `` `common.sh` (validate_env) — no check of VPN_DNS `` was
  shown as `F721  common.sh — (validate_env)`: the text was cut at the first
  « — ». A part in parentheses right after the path now goes in front of the
  next part: `common.sh — (validate_env) no check of VPN_DNS` (F722).

## 0.12.10 — 2026-12-15

- **«Отдельная задача» no longer stops a turn when it names a thing.** The
  Stop hook took a Task Scheduler task for a deferred finding: «отдельная
  задача на каждую копию» and «создаёт отдельную задачу» each stopped a turn,
  and so did «ревью отдельной задачи», a task of a plan (F792). The word
  «задача» now counts only where something is said to be one, or to go into
  one: «это отдельная задача», «— отдельная задача», «в отдельную задачу»,
  «отдельной задачей». In the guard log these forms are the two real
  deferrals, and they are still caught. «Отдельной задачи не было» is now read
  as a negation. «Отдельный вопрос», «тикет» and «фикс» work as before.

## 0.12.9 — 2026-12-05

- **The prompt hook gives the model its ids.** Before each prompt,
  `findings-hook` names the ids that the next three new findings will get:
  `open them with F722, F723, F724`. The model opens the items with them and
  runs no command. Before, it had to run `findings reserve N` first. It
  sometimes skipped the call, and the item came out without an id, which was
  then shown only under the reply (F721). More than three items still need
  `findings reserve N`. Nothing is reserved for the ids the hook names. If
  another session records first, the item gets the next free id, and the line
  under the reply shows it.
- **The hook now speaks in every project.** A project with no open findings
  gets the line with the ids only. Before, the hook said nothing there.

## 0.12.8 — 2026-11-24

- **The descriptions have no angle brackets.** `fix <ids>` is now `fix IDS` in
  `commands/findings.md` and `skills/findings/SKILL.md`. Claude Code showed
  `<ids>` in its skill list as `&lt;ids&gt;`, and the Agent Skills schema
  rejects XML tags in a description. Found by NVIDIA SkillEvaluator 1.2.0.
- **`AGENTS.md`, `CLAUDE.md` and `kb/` are no longer tracked.** They were
  committed by an assistant session on 2026-11-06, not by a decision of the
  owner. `.gitignore` now carries the canonical ai-gitignore block. The files
  stay on disk, and earlier commits still hold them: history is not rewritten.

## 0.12.7 — 2026-11-09

- **The section is never printed twice.** When its items carry no ledger ids,
  or ids that are not theirs, the Stop hook no longer continues the turn to have
  the section printed again: that showed the same findings twice, three times
  in four weeks. It records the items and shows under the reply the id each one
  got, `findings recorded: 1. F573 …`, and a ready answer built from those ids,
  `Decide in one line: /findings fix|park|skip|done|open F573`. The rule and both
  READMEs say so. A finding buried in the body still continues the turn once.

## 0.12.6 — 2026-11-07

- **A free guessed id is kept.** A resumed session skipped `findings reserve`
  and went on counting from its last id: F493. That id was an unused
  reservation of another session, five days old, so the item went in as F557
  and the section was printed again: the same text twice, with two numbers. An
  item now keeps the id it carries when no finding has it and it is this
  session's reservation, another session's unused reservation older than an
  hour, or the next id not yet handed out. Then the chat and the ledger agree
  and nothing is printed twice. A taken id, or a fresh reservation of another
  session, still gets the next free one.
- **The hook says what holds a taken id.** It said "which is another finding"
  for F493, which was no finding. It now says "which another session reserved,
  or nobody handed out" where no finding has the id.

## 0.12.5 — 2026-11-06

- **The prompt hook says, before the reply, where ids come from.** Every turn
  with open findings, `findings-hook` adds: `New findings: run findings reserve N
  first and open each item with the id it prints; never write an F number it did
  not print.` The Stop hook only catches a guessed id after the reply, and
  opencode, which cannot continue a turn, not at all; this line comes first, in
  all three assistants.
- **A reworded copy of a finding with no path is a duplicate.** Such a finding
  takes its place from its first words, and the duplicate check compared texts
  only where the places matched: F552 (texts 0.74 alike) was recorded beside
  F551. A place made of words — with spaces, so not a path or a name — no
  longer has to match; the texts in the project decide.

## 0.12.4 — 2026-11-06

- **The Stop hook says when an item carried another finding's id.** A model
  that skipped `findings reserve` guessed F547 and F548; both belonged to other
  findings, so the items were recorded as F550 and F551, and the hook's reason
  said "items without their ledger ids" — the same findings seemed to have two
  numbers. The reason now names it: `item 1 carried F547, which is another
  finding (ids come from findings reserve, not guessed)`. An item with no id at
  all still gets "carries no ledger id".
- **A section printed again, reworded, records nothing new.** A finding with no
  path takes its place from its first words. Printed again with its id but in
  other words, it no longer matched, and F552 was recorded beside F551. An id
  that the same session recorded within the last 15 minutes now names that
  finding.
- **Work notes in `kb/`, and an `AGENTS.md` entry point.** Where things stand,
  where each part lives in `bin/findings`, the traps and checks before a
  release, and why output meant for a person appears only in a terminal.
  `AGENTS.md` names the checks and what proves a task done; `CLAUDE.md`
  imports it.

## 0.12.3 — 2026-11-03

- **Where a finding was found is coloured too.** Under a row of
  `findings list --long`, and in the head of each session of `findings sessions`,
  the IDE (`claude session`) is cyan, the session id bright green and the
  directory (`cwd …`) bright yellow.
- **The help is coloured in a terminal**: headings bold yellow, commands bright
  cyan, `# notes` dim. In a pipe it stays plain text, as every listing does.
- Both READMEs list every colour in one table.

## 0.12.2 — 2026-11-03

- **`findings -h` says that every command has its own help**, how to open it
  and which topics there are. Before, only the last line of COMMANDS said so.
- **`findings sessions -h`** (and `-h` or `--help` after any command) prints
  the same section as `findings help sessions`, with its examples, instead of
  argparse's usage line.

## 0.12.1 — 2026-11-03

- **`findings -h` is one short page.** 0.12.0 printed the whole manual, about
  150 lines, and nobody reads that. `-h` now prints one line on what findings
  is, the commands with one line each, and the files: about 20 lines. The
  sections stay behind `findings help COMMAND`, each cut to 4-7 examples and a
  short example of the output: `findings help sessions`, `findings help skip`.
- **The READMEs say what the tool does now.** The example section has the
  ledger ids and the project groups of 0.9.1 and 0.9.3, and the two lines a
  section ends with. A section without ids no longer "does not block": since
  0.9.3 the hook asks for it again. The opencode row names both plugin
  generations. Usage is split into the assistant and the terminal, Tab
  completion has a table of its own, and Files and Uninstall name the
  completion file.

## 0.12.0 — 2026-11-03

- **`findings --help` is laid out like `awsv help`.** It was a run of themed
  blocks, and the options of one command were spread over several of them. Now:
  a short head, START HERE, COMMANDS with one line each, FILES, then a section
  per command in which every option stands on its own line with an example and
  what it does. `findings help COMMAND` prints one section: `findings help
  sessions`, `findings help skip`; also `project`, `colour`, `completion` and
  `hooks`. An unknown topic lists the topics.
- **`findings list --long`** (`-l`) prints the session and the directory of each
  finding under its row: `claude session 50af0012-… · cwd /AI_P/azure`. In a
  terminal it is on by itself. The `/findings` command reads the list through a
  pipe and gets the rows as before.

## 0.11.5 — 2026-11-03

- **No command is `list`, with options too.** `findings --session 50af0012`
  failed with `invalid choice`: argparse took the session id for a command.
  A first word that is an option or a path now means `list`:
  `findings --session ID`, `findings /srv/app`, `findings --scope all`. A
  mistyped command is still refused.
- **The options of a decision by filter are shown in full commands.** The help
  listed `--session`, `-p`, `--status` and `--yes` on their own, and they read as
  options of `findings` itself. Each now stands in a command with its verb,
  `findings skip --session 50af0012`, the block says the options go after
  `done`, `skip`, `park` or `open`, and it shows how to list the same selection
  first.

## 0.11.4 — 2026-11-03

- **Tab completes every option.** The completion listed the options of six
  commands by hand: `brief`, `set` and `compact` had none, and no command had
  `--help`. They now come from the parsers themselves, through
  `findings __complete flags <command>`, so a new option is offered at once.
  `findings -<Tab>` offers `--help` and `-h`.
- **`findings done --help`** (and `skip`, `park`, `open`) prints the options of
  a decision by filter. It used to fail as an unknown id.

## 0.11.3 — 2026-11-03

- **`findings sessions` says what it lists.** The rows of open findings carried
  no status, because only a status other than open was marked, and the list read
  as findings with no status at all. The output now opens with a line naming the
  statuses, the IDE and the projects, for example
  `findings by session — status open, Codex, every project, newest session
  first — other statuses: --status open,park | any`, and every row ends with its
  status: `(open)`, `(park)`, `(skip)` or `(done)`. This holds for every
  `--ide`.

## 0.11.2 — 2026-11-03

- **The `fresh` line puts `--` before the prompt.** A shell function such as
  `claude() { command claude --mcp-config ~/.claude/mcp.json "$@"; }` leaves the
  prompt right after `--mcp-config`, which takes any number of files.
  `claude "$(findings brief F127)"` then failed with `Invalid MCP configuration:
  … ENAMETOOLONG`, because the brief was read as a file name. The lines are now
  `claude -- "$(findings brief F12)"` and `codex -- …`. In PowerShell the
  separator is quoted, `'--'`. opencode takes the prompt as the value of
  `--prompt` and is unchanged.

## 0.11.1 — 2026-11-03

- **Tab offers the ids of this project, by number.** It offered all 149 open
  ids of every project, in the order bash sorts words: F10 F128 F18 F8. Now
  it offers the findings of the project of the current directory, found as
  `findings list` finds it, and all of them only where that project has none.
  They come in numeric order (`compopt -o nosort`, bash 4.4 and newer).
- **`findings fix` in a terminal prints the line that starts an IDE.** It
  printed "for the assistant: fix, verify…", which tells a person nothing. Run
  in a terminal, it now prints `cd /srv/app && claude "$(findings brief F12)"`
  for the project and IDE of each finding, and `findings done` for later. The
  assistant, which reads the output through a pipe, still gets its line.

## 0.11.0 — 2026-11-03

- **Tab completion for bash.** `./install.sh` puts `bin/findings-completion.bash`
  into `~/.local/share/bash-completion/completions/findings` (or the first
  directory of `BASH_COMPLETION_USER_DIR`), `uninstall.sh` removes it, and
  `release.sh check` compares it. Tab offers the commands, the open finding ids
  after `done`, `skip`, `park`, `fix` and `brief`, the parked, skipped and done
  ones after `open`, the IDEs after `--ide`, the statuses after `--status`, the
  session ids after `--session`, and directories with the known projects after
  `-p` and as the path of `list` and `sessions`. The words come from a new
  hidden command, `findings __complete`, which reads the ledger only, so a Tab
  takes about 0.1 s. The command list comes from there too, so the completion
  cannot fall behind the CLI. Works with the bash 3.2 that macOS ships.

## 0.10.9 — 2026-10-19

- **A ready answer may decide this session's earlier findings** (F398). The
  Stop hook blocked `fix F397 · done F395`: F395 was not an item of the section,
  so it was taken for an invented id. An id this session recorded before is a
  decision on it, and passes. An id from another session still blocks, as
  `park F1-F3` did.

## 0.10.8 — 2026-10-19

- **`findings --help` explains decisions by filter in full.** A section of its
  own, "Decide many at once, by filter", gives seven examples, each flag with
  its default, how the question and `--yes` work, what happens with no terminal
  or nothing selected, and why `fix` takes ids only. The usage block names the
  form: `findings done|skip|park|open --session ID | -p PATH [--status S] [--yes]`.

## 0.10.7 — 2026-10-19

- **One decision for a whole session or project.**
  `findings skip --session 50af0012` and `findings done -p /srv/app` decide
  every open or parked finding the filter selects; both filters together
  narrow it further, and `--status` picks other statuses. `open` takes the
  parked, skipped and done ones by default. The command lists the findings and
  asks first; `--yes` applies without asking, and with no terminal to ask on it
  is required. `fix` still takes ids only: a fix is work for the assistant.

## 0.10.6 — 2026-10-19

- **A negation defers nothing** (F397). The Stop hook blocked the reply
  "F396 закрыта сейчас, отдельной задачи нет" as a deferred finding: the
  pattern matched "отдельной задачи" and did not read the "нет" after it. The
  pattern now passes "отдельной задачи нет", "не отдельная задача" and
  "отдельной задачи не нужно", and in English "no separate task" and "not a
  separate task". "…как часть отдельной задачи" still blocks.

## 0.10.5 — 2026-10-19

- **A path names the project to list** (F396). `findings list /srv/app` and
  `findings sessions /srv/app` list the project of that path, and so does
  `--scope /srv/app` or `--scope=/srv/app`. Both used to fail:
  `unrecognized arguments` and `invalid choice`. A mistyped scope word still
  gets argparse's error.
- **Outside git, listing walks up to the project.** Every directory outside
  git was a project of its own, so `findings list` in a subdirectory showed
  `nothing open` while its parent had open findings. `list`, `count` and
  `sessions` now stop at the nearest directory, the path itself or one above,
  that the ledger has findings filed under. Recording is unchanged.
- `findings --help` and both READMEs say what a project is.

## 0.10.4 — 2026-10-19

- **`findings sessions` writes its lines for PowerShell on Windows** (F395).
  `cd DIR && …` does not run in PowerShell 5.1, and `"$(…)"` joins the lines of
  the brief with spaces. On Windows the lines are now
  `Set-Location 'DIR'; claude (findings brief F12 | Out-String)`.
  `FINDINGS_SHELL=posix|powershell` picks the form by hand. Not yet run on real
  Windows.
- **Colour on the Windows console.** The console shows escape codes only after
  it is asked to (virtual terminal mode). findings asks; a console that refuses
  gets plain text.
- **The opencode database is found where opencode puts it.** `OPENCODE_DB` and
  `XDG_DATA_HOME` are honoured, as opencode does, before
  `~/.local/share/opencode`.
- **The READMEs name `findings --help`.**

## 0.10.3 — 2026-10-19

- **Colours in a terminal, one per meaning.** `findings sessions` and
  `findings list` show `last …` in bright green, `[related]` in cyan,
  `[unrelated]` in yellow and `[urgent]` in bold bright red. Only when the output
  goes to a terminal: an assistant, a hook or `$(findings brief …)` gets plain
  text, and the hook's own listing is never coloured. `NO_COLOR=1` or
  `FINDINGS_COLOR=never` turns colour off; `FINDINGS_COLOR=always` keeps it in a
  pipe, for `less -R`.

## 0.10.2 — 2026-10-19

- **Each IDE has its own example.** `findings --help` showed `--ide codex` and
  named the other two in brackets, so `--ide claude` read as missing. The help
  now gives `--ide claude`, `--ide codex` and `--ide opencode` one line each,
  and the `resume` and `fresh` commands of each IDE. The READMEs, in both
  languages, give the same commands as a table and the three `--ide` examples.

## 0.10.1 — 2026-10-19

- **`findings --help` shows examples, the decisions first.** It was the bare
  argparse list of subcommand names, and `done`, `skip`, `park` and `open` were
  not in it: they are read before argparse. The help now groups the commands
  like `claude-sessions --help` does, one example per line with what it does:
  decisions in a terminal, `sessions` and `brief`, lists, and the commands the
  hooks use. `findings -h` and `findings help` print the same.
- **`findings sessions` ends with how to decide in the terminal:**
  `findings done|skip|park F<id>`. Only a fix needs the IDE, through the
  `resume` or `fresh` line.

## 0.10.0 — 2026-10-19

- **`findings sessions`: the open findings by the session that found them.**
  It runs in a terminal, not in the assistant, so a long session does not read
  its output again on every call. The ledger keeps the session id. The IDE, the
  directory of the session, its title and its last activity come from the IDE's
  own files: the Claude Code transcript, the Codex rollout and
  `session_index.jsonl`, the `session` table of `opencode.db`. Each session
  ends with a `resume` command and a `fresh` command for each project its
  findings were filed under. When a transcript is gone, the IDE is known from the
  shape of the id, and only `fresh` is shown. `--ide` keeps one IDE,
  `--scope project` one project.
- **`findings brief F<id>…`: the prompt for a fresh session.** It gives each
  finding with its project, place and source session, and the task: check that
  the defect is still there, fix it, verify the fix, run `findings done`.

## 0.9.3 — 2026-10-19

- **The chat shows the ledger's ids, not invented ones.** A model that skipped
  `findings reserve` printed its items without ids and wrote its own ready
  answer, `park F1-F3`. Those three ids belonged to unrelated findings; the
  items had been recorded as F383-F385. The Stop hook now continues the turn
  once when an item carries no id, or when the ready answer names an id that
  is not in the section. Its instruction lists the id and project each item
  got (`1 → F383 (/opt/…)`), and the model prints the section again with
  them. A section printed with the right ids passes, and the hook no longer
  shows "already recorded" for it.

## 0.9.2 — 2026-10-16

- **The OpenCode plugin loads in OpenCode 2.** OpenCode 2 accepts only a
  plugin that exports a default object with an `id` and `setup()`. The old
  `export const FindingsPlugin` alone failed at load, so no section was
  recorded. `plugins/opencode/findings.ts` now exports both shapes: OpenCode 2
  calls `setup()`, OpenCode 1 calls `server()`. In OpenCode 2 the plugin
  records the section when the turn ends (`session.execution.succeeded`) and
  adds the open counts to the system prompt through the `context` hook. It no
  longer uses the Bun `$` helper.

## 0.9.1 — 2026-10-14

- **The section of new findings groups them by project.** When the items of
  one section belong to more than one project, the rule now puts them under a
  label line per project: the project of the working directory first, as
  `` `<path>` — this project: ``, then each other project by its path. The
  ledger files a finding the same way, so the reader sees where each one will
  be listed before running `/findings project`. The labels are plain lines,
  not headings or numbered items, so the Stop hook skips them; numbering runs
  through all groups. A section with one project has no labels.

## 0.9.0 — 2026-10-14

- **`findings list` tells this session's findings from the rest.** The project
  and all-projects digests now put this session's findings under
  `this session — fix here:` and the others under `other sessions`, with one
  line: fix those after `/clear`, `/compact` or in a new session. The count
  line of the session digest says the same. A fix run in a long session
  re-reads its whole context on every call: one `/findings fix` of a finding
  from another session cost 53 calls at about 566k tokens each. `/findings`
  keeps the two groups in its reply and puts such a fix behind a context
  reset: `/clear → /findings fix 127,128`.

## 0.8.14 — 2026-10-10

- **The rule tells Codex to write `$findings`.** All three assistants read
  `rules/found-defects-last.md`, and every example in it says `/findings`, so a
  model in Codex copied a slash command that Codex does not have into its ready
  answers. The rule now says, beside the ready-answer example and beside the
  list of commands, that in Codex the command is the skill `$findings` (F218).

## 0.8.13 — 2026-10-10

- **In Codex the Stop hook's ready answer starts with `$findings`.** The line it
  adds under a section without one, `Decide in one line: /findings fix|park|…`,
  named a slash command that Codex does not have. The hook now tells the two
  assistants apart: a transcript under `.codex/`, or, with no transcript, the
  `turn_id` field that only Codex puts in the Stop payload (F217).

## 0.8.12 — 2026-10-10

- **`findings list` names the CLI as the next step, not `/findings project`.**
  The line counting open findings from other sessions ended in a slash command,
  and Codex calls the same command `$findings`. It now ends in
  `findings list --scope project`, which works from any shell and any assistant.
- **The "nothing open" line is written in the language of the session.** In
  Codex it came out in English after a Russian reply, because the command asked
  only for the verb help to be translated.

## 0.8.11 — 2026-10-10

- **An empty digest is one line, not a form to fill.** With nothing open,
  `$findings list` in Codex still wrote the answer line and the list of verbs,
  and the answer line came out as a lone `project`. Now, with nothing open, the
  reply is the list and one line that says so; when the list counts open
  findings elsewhere in the project, that line names `project` as the next step.
- `/findings list` (and `$findings list`) means the same as `/findings` with no
  argument. The model had guessed it right, but the command did not say so.

## 0.8.10 — 2026-10-10

- **Codex gets the command as a skill: `$findings`.** Codex has no user slash
  commands, so until now it had only the rule, and the reply format of
  `commands/findings.md` (the digest, the recommendation line per item, the
  answer line) never reached it. `install.sh` now writes
  `~/.codex/skills/findings/SKILL.md`, `uninstall.sh` removes it, and
  `release.sh check` compares it with the checkout. The skill is built from the
  command by `lib/skill.sh`; `tests/test_install.sh` fails when the committed
  copy differs from what the command builds.

## 0.8.9 — 2026-10-10

- **`/findings` asks for the place in every recommendation line.** The line under
  each open item now reads `F<id> — <project>, <path>: fix|park|skip — <why>`.
  It is read without the digest above it, and `F215 — fix. False positive
  reproduces in one line` did not say which code it was about.

## 0.8.8 — 2026-10-10

- **A digest no longer records its items again.** A digest repeats open
  findings under their ids, usually in fewer words. When the text was short
  enough to fall under the similarity threshold, the hook recorded the item
  as a new finding with a new id: F210 and F211 came back as F213 and F214.
  An item that carries the id of a recorded finding at the same place is now
  that finding. The same id at another place is still a wrong number and gets
  the next free id, as before (F216).

## 0.8.7 — 2026-10-09

### Fixed

- **A read-only ledger gives one line, not a traceback.** In the Codex
  `workspace-write` sandbox `~/.local/state` is a read-only file system, and
  `findings reserve` died with `OSError: [Errno 30]` and a Python traceback
  (F195). It now prints `findings: the ledger is not writable here (…) — write
  the items without ids; the Stop hook numbers them` and exits 1, which is
  what the rule already tells the model to do.

## 0.8.6 — 2026-10-09

### Security

- **The prompt hook no longer repeats an urgent finding in full.** It put the
  whole text of every open `[urgent]` finding into the context of every prompt,
  with no length limit. That text can quote a web page or a repository the
  model read, so a planted instruction rode along on every turn until someone
  decided the finding. Each urgent finding is now one line of at most 200
  characters, and a line before the list says it is data, not instructions.
  Found by a security review.

## 0.8.5 — 2026-10-04

### Fixed

- **Both READMEs no longer retell the changelog.** "The three blocks in the
  live log were all false positives, fixed in 0.4.1 and 0.4.4" told the reader
  about versions they do not have; the paragraph keeps the measurement and
  what a false positive looks like.

## 0.8.4 — 2026-10-04

### Fixed

- **macOS: in `install.sh`, `uninstall.sh` and `release.sh`, paths printed as `~/…` came out as `\~/…` under bash 3.2 — the `/bin/bash`
  macOS still ships — because `${x/#$HOME/\~}` keeps the backslash before bash
  4.3. A `tilde` function replaces it; measured in the `bash:3.2` image.**

## 0.8.3 — 2026-10-04

### Fixed

- **README.md:** "Replayed over every Claude Code reply…, it would have fired"
  had a dangling participle — the replies were replayed, not the hook — and ran
  54 words. It is three sentences now. Found by a docs-techwriter review of the
  English READMEs.

## 0.8.2 — 2026-10-04

### Fixed

- **README.RU.md reads as Russian in four places**, found by a docs-techwriter
  review: «хук перед запросом сообщает ID модели» read as "the model's ID"
  where it meant "tells the model the session ID"; an elliptic «То же с…»; a
  dangling «его»; «Бесконечно он не растёт», with a pronoun for the ledger. The
  English README is unchanged.

## 0.8.1 — 2026-10-04

### Fixed

- **A section under another heading is recorded.** "## Найдено по пути"
  matched none of the known headings, so F90–F92 were reserved, shown in the
  chat, and never written; `findings fix F90` then said "no such id". The
  parser now takes "найдено попутно / по ходу / по пути / по дороге /
  заодно", "попутно найдено", "попутные находки", "found along / on the
  way"; the rule names the one heading to use per language.
- **A section written mid-turn is recorded.** The Stop payload carries only
  the last text block; a section followed by AskUserQuestion or more tool
  calls was never seen (F87). In Claude Code the hook now reads every
  assistant text of the turn from the transcript. Codex still gets the last
  block only; the rule asks for the section at the very end of the turn.

## 0.8.0 — 2026-10-04

### Added

- **Several decisions in one line.** `findings skip F80 fix F85` and
  `findings park 4-9 · fix 12` set every status in the line, and print the
  `fix` ids for the assistant to work on; `/findings` takes the same line.
  The mini-help has been suggesting this form since 0.7.0 (`park F10-F13 ·
  fix F18`), and the CLI could not read it.

### Fixed

- **A bad answer no longer crashes the CLI or half-applies.** A word that is
  not an id (`skip F2 fix F1` used to fail on "fix", a stray `-` likewise)
  ended in a Python traceback. Now it is one line naming the word, and every
  id is checked before anything is written: an unknown id anywhere in the
  line changes nothing.

## 0.7.0 — 2026-10-04

### Added

- **The mini-help is under every section, and the hook backs it up.** The
  rule asked for the ready answer and the `fix · park · skip · done · open`
  line only under the closing digest, so a section of new findings came
  without them. Now the rule asks for both under every section; when a
  section names neither `park` nor `skip`, the Stop hook shows the two lines
  under the reply itself, with the section's ids, in the heading's language.

### Changed

- **The notice says what each finding is, not only where.** A line was the
  chat number, the id and the full path; with several findings in one file
  that did not tell them apart. Now it is the chat number, the id, the file
  name and the first ~60 characters of what is wrong:
  `1. F79  2026-10-04.md:33 — сводка memsearch пишет «…`.

## 0.6.0 — 2026-10-04

### Added

- **The hook says which F number each item got, when the reply did not.**
  A session started after 0.5.0 still wrote its items without ids: the rule
  asks the model to run `findings reserve`, and it did not. Now, when an item
  comes without its id, gets a different one, or is already in the ledger,
  the Stop hook shows a notice under the reply — chat number, id and path per
  item, `(already recorded: <status>)` for a duplicate. It does not block the
  reply. Silent when every item carries the id it was recorded under.

## 0.5.1 — 2026-10-03

### Fixed

- **The README's guard figure is measured again, and says how.** "26 of 1157
  replies, nearly all on target" had no recorded method, and the live log
  disagreed (three blocks, all false). Replayed over every Claude Code reply on
  the machine: 53 of 3236 (1.6%), about seven in ten real when read one by
  one, most of them from before the rule.

## 0.5.0 — 2026-10-03

### Added

- **A new finding carries its id in the chat.** `findings reserve N` hands out
  the next N ids before the reply is written; each item of the section opens
  with one (`1. F60: [related] …`), and the hook records the item under it.
  The reader answers `/findings fix F60` straight from the reply. An id
  reserved by another session, or never reserved, is not taken — the item gets
  the next free id, as before. Reservations younger than a day survive
  compaction. The rule asks for the ids; without a shell, items go without
  them and are numbered by the hook.

## 0.4.6 — 2026-10-03

### Changed

- **Every digest ends with the same two lines.** The rule now fixes them: a
  ready answer from the real ids, then a one-line mini-help naming `fix`,
  `park`, `skip`, `done` and `open`. A closing digest had improvised its own
  hint with two verbs only. `/findings` uses the same one-line mini-help in
  place of its five-line list.

## 0.4.5 — 2026-10-02

### Changed

- **A recorded finding is always named by its ledger id.** The rule now says
  that any later mention of a finding carries its `F` number and the ready
  command (`/findings fix F51`), and that the model runs `findings list` for
  the id itself. A reply had sent the reader to look the id up.

## 0.4.4 — 2026-10-02

### Fixed

- **"попутно нашёл и исправил" no longer fires the guard.** A defect found and
  already fixed defers nothing; the pattern now skips a find followed by
  "и исправил / починил / поправил / устранил", and "found and fixed" in
  English. All three blocks in the tuning log were false positives, this one
  the third.

### Changed

- **The guard's reason is three lines, not eight.** Claude Code shows it to
  the user as "Stop hook error", so it now holds the quoted phrase and one
  instruction; the section format is left to the rule file the model already
  has. The quoted context around the phrase is 60 characters each side, down
  from 100.

## 0.4.3 — 2026-10-02

### Changed

- **`/findings` answers from the ledger alone.** A reply had cross-checked a
  finding's status against a memsearch note and reported the disagreement.
  The command now says the `findings` CLI is the only source, and that memory
  notes, transcripts and other stores are neither consulted nor mentioned.

## 0.4.2 — 2026-10-02

### Changed

- **`/findings` lists every decision, not only the recommended one.** Under
  the ready-to-send answer it now prints one line with `fix`, `park`, `skip`,
  `done` and `open`, each with what it does, so the verbs need not be
  remembered.

## 0.4.1 — 2026-10-02

### Fixed

- **"отдельные вопросы" no longer reads as a deferral.** The pattern for
  "отдельная задача / отдельный вопрос" matched any form of the adjective, so
  a reply that counted questions ("записаны как отдельные вопросы") was sent
  back for a section it already had. It now matches the singular forms only.
  Both blocks in the tuning log were this case.
- **A continuation numbers on from the section already printed.** When the
  reply already ended with a found-defects section of N items, the guard still
  asked for "the final section", and the model printed a second one numbered
  from 1 — two lists both holding an item 2. The reason now says the section
  exists and asks for the missing items only, numbered from N+1.

## 0.4.0 — 2026-10-01

### Added

- **The ledger compacts itself.** Past `FINDINGS_COMPACT_BYTES` (1 MiB) it is
  rewritten to one record per finding at its current status, and `done`
  findings older than `FINDINGS_ARCHIVE_DAYS` (30) move to `archive.jsonl`.
  `skip` stays, so a declined finding still does not come back. On 10 000
  findings: 6.1 MiB to 2.1 MiB, the prompt hook 433 ms to 188 ms.
  `findings compact` runs it now; `findings list --archive` shows the
  archive; `findings set` on an archived id says where it went. Ids are never
  reused: the highest one handed out is kept in the ledger's first line.

### Changed

- **Writers lock `ledger.lock`, not the ledger.** Compaction replaces the
  ledger; a writer that had waited on the old file would have appended to a
  file no longer there.
- **The prompt hook reads the ledger once,** not twice.

### Fixed

- **Windows: every file is opened as UTF-8.** Without it Python uses the ANSI
  code page there, and the first Cyrillic finding would have failed to record —
  silently, since the guard never blocks on a ledger error.

## 0.3.1 — 2026-10-01

### Fixed

- **The Windows check in step 5 is plain ASCII.** Windows PowerShell 5.1 pipes
  text to a native program in ASCII, so the dashes in the sample reply would
  have reached Python as `?`. The record still worked; the sample no longer
  depends on the console encoding.

## 0.3.0 — 2026-10-01

### Added

- **Windows, by hand.** README.WIN.md and README.WIN.ru.md: six PowerShell
  steps, no shell scripts. Every command in them was run verbatim in
  PowerShell 7 against a temporary HOME; real Windows is untested and the
  files say so. The Opencode plugin is not available there (it needs a POSIX
  shell).
- **`lib/wire.py --python EXE`** runs the hooks through an interpreter:
  Claude Code gets the exec form (`"command": "python", "args": [script]`, no
  shell, no quoting), Codex `python "script"`. Both forms are recognised as
  ours on the next run and on --remove.
- **`bin/findings.cmd`** so `findings` can be typed on Windows.

### Fixed

- **`bin/findings` no longer needs `fcntl`**, which Windows does not have; it
  locks with `msvcrt.locking` there.
- **A Windows path routes a finding** (`C:\x\y.py`, `C:/x/y.py`), not only
  `/…` and `~/…`.
- **wire.py backups on Windows** would have been written to the root of the
  drive: the name was built by replacing `/` in a path made of `\`.

## 0.2.0 — 2026-10-01

### Changed

- **`/findings` shows this session by default.** A directory where unrelated
  tasks run side by side gave every session everyone's findings. The default
  is now what this session found — every project it filed them under — plus
  one line counting what else is open in the project, so nothing undecided
  drops out of sight. `/findings project` and `/findings all` give the wider
  views; `findings list --scope session|project|all`, `--session ID` (a prefix
  is enough).
- **The session id reaches every assistant.** Claude Code sets
  `$CLAUDE_CODE_SESSION_ID` in the shell; Codex and Opencode do not, so the
  prompt hook now names the session to the model, and the Opencode plugin
  passes its `sessionID` to the hook (cached per session). With no id at all,
  `list` shows the whole project and says so.

## 0.1.1 — 2026-10-01

### Fixed

- **`FOUND_DEFECTS_GUARD=off` no longer stops the ledger.** Recording sat
  inside the guard after the switch, so turning off the check for buried
  findings silently turned off recording as well. The section is recorded
  first now; `FINDINGS_RECORD=off` is the switch for that.
- **`FINDINGS_RECORD=off` works in Opencode.** Only the Stop hook read it; the
  Opencode plugin calls `findings record`, which ignored it. The CLI checks it
  itself now, so the switch means the same in every assistant.
- **`--help` of install.sh and release.sh** used `\?` in sed, a GNU extension.
- **The README described the ledger as written into repositories.** It is one
  file; the repository is a `project` label `/findings` filters on. Also
  corrected: the prompt hook is silent when nothing is *open* (parked findings
  do not count); `-p PATH` is documented; macOS is untested, not supported.
- **The rule said Opencode cannot record.** Its plugin does; it only cannot
  block the end of a turn.

## 0.1.0 — 2026-10-01

First release as a repository of its own. Until now the same files lived in a
personal config canon.

### Added

- **The rule** (`rules/found-defects-last.md`): a defect noticed along the way
  goes into a final "Found along the way" section, one line each, tagged
  `[related]`/`[unrelated]`, `[urgent]` for a leaked secret, data loss or a
  production outage, ending with an offer to fix. Shown once; only `[urgent]`
  repeats; the digest goes out when the task closes.
- **The ledger** (`bin/findings`): one append-only JSONL log, global ids,
  statuses open/park/skip/done, `flock` on write. A finding is filed under the
  git repository its path points at. A duplicate of an open, parked or skipped
  finding is not added again; a duplicate of a done one is (a regression).
- **The guard** (`bin/found-defects-guard`, Stop hook in Claude Code and Codex):
  records the reply's section, and continues the turn once when a deferring
  phrase sits in the body or the section is not last. 2.2% of 1157 real replies.
- **The prompt hook** (`bin/findings-hook`, UserPromptSubmit): open, urgent and
  parked counts plus each urgent finding; silent for a project with none.
- **The Opencode plugin** (`plugins/opencode/findings.ts`): records on
  `session.idle`, adds the counts to the system prompt (cached 30 s).
- **`/findings`** for Claude Code and Opencode: the digest in the reply itself,
  a recommendation per item and a ready answer line — the tool output is
  collapsed in the terminal, so a reply without the list shows nothing.
- `install.sh`, `uninstall.sh`, `lib/wire.py`, `release.sh`; 70 test cases.
