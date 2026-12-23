# Banzai

**Spec-driven development for Claude Code: a plan before the code, an
independent review after it, and every document kept in your repository as
Markdown.**

[![CI](https://github.com/Parabolic-Technologies/banzai-claude-plugin/actions/workflows/ci.yml/badge.svg)](https://github.com/Parabolic-Technologies/banzai-claude-plugin/actions/workflows/ci.yml)
[![License: Apache-2.0](https://img.shields.io/badge/License-Apache--2.0-blue)](LICENSE)

[Quick start](#quick-start) · [Choose a command](#choose-a-command) ·
[Two ways to supervise](#two-ways-to-supervise) · [Install](#install) ·
[How it works](#how-it-works) · [Limits](#limits)

| An AI coding agent                                             | With Banzai                                                                                                                                         |
| -------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------- |
| starts writing code before you have agreed on what to build.   | It writes a plan first. After `/banzai:feature` the file tools write no source file until you approve the plan with one click.                      |
| reports on its own change.                                     | A reviewer with fresh context and no file-writing tool checks the change, and in `/banzai:auto` and `/banzai:plan` the plan before any code.        |
| decides things on the way that are gone with the conversation. | Requirements, plan, report and review are Markdown files in your project, and each choice the model made for you is named.                          |
| gets the same supervision for every task.                      | You choose task by task: approve the plan before the code, read the reviewed result after it, or make a small fix with no plan.                     |

Banzai is a Claude Code plugin: eight slash commands and one guardrail
hook.

## Quick start

In your project's directory:

```bash
claude plugin marketplace add Parabolic-Technologies/banzai-claude-plugin
claude plugin install banzai@parabolic-plugins --scope project
```

Then start Claude Code there, type `/banzai:setup` once, and give it a first
piece of work:

```text
/banzai:feature let the greet CLI print the greeting in upper case
```

This needs Claude Code 2.1.327 or later, Node.js 22 or later and a project
in Git. [Install](#install) covers an install for all your projects, what
`setup` writes and the steps for a team.

A `/banzai:feature` session, shortened:

![A shortened /banzai:feature session in a terminal, in four steps. You type the command and what to build. The model reads the code and writes plan.md. The approval dialog quotes the plan, names the file the answer approves, and offers Yes and No. After Yes the model changes the code and the tests, runs npm test, writes report.md and names the review command.](assets/feature-demo.svg)

## Choose a command

You type every command yourself. The model can start one only when your
message names it with its slash, and the hook does not count that as typed.
A command that you paste whole can reach the session as pasted text, which
Claude Code does not run: the session then says so and shows the command to
type.

| Command                           | Use it for                                                        |
| --------------------------------- | ----------------------------------------------------------------- |
| `/banzai:setup`                   | Prepare a project, once.                                          |
| `/banzai:fix <what to change>`    | A small, direct change with no plan.                              |
| `/banzai:feature <what to build>` | Planned work: plan, your approval, code, tests, report.           |
| `/banzai:auto <what to build>`    | Planned work with no approval: plan, code, review, fixes, report. |
| `/banzai:plan <what to build>`    | Prepare planned work: questions, plan, plan audit. No code.       |
| `/banzai:review [work]`           | An independent review of a finished change, or of a plan.         |
| `/banzai:gpt-review [work]`       | A second review by an OpenAI GPT model.                           |
| `/banzai:epic <mode>`             | Work too large for one plan; see [Large work](#large-work).       |

Always type the full name. A bare `/review` or `/plan` is a different
command.

A *work* is one change with its own directory,
`documentation/work/<work>/`. Its name is the date and the subject, such as
`261118-greet-upper-case`, and that name is what `[work]` stands for.

For example:

```text
/banzai:fix correct the typo in the usage message
/banzai:feature let the greet CLI print the greeting in upper case
/banzai:auto let the greet CLI print the greeting in upper case
/banzai:plan let the greet CLI greet in other languages too
```

## Two ways to supervise

For planned work you pick one for each task by the command you type.

|                       | Human in the loop                             | Human on the loop                                                |
| --------------------- | --------------------------------------------- | ---------------------------------------------------------------- |
| Command               | `/banzai:feature`                             | `/banzai:auto`                                                   |
| You are asked         | Before the code: one click approves the plan. | At the start only: up to four questions in one dialog.           |
| Who checks the plan   | You, and `/banzai:review` when you type it.   | An independent reviewer, before any code.                        |
| Who checks the change | You, and `/banzai:review` when you type it.   | An independent reviewer, with one round of fixes after it.       |
| Source files          | The file tools write none until you approve.  | Not held back by the hook.                                       |
| You read              | The plan, then the places the message names.  | The last message, then the places it names.                      |
| Use it for            | Work you want to steer before it is built.    | Work you are willing to check after it is built.                 |

In the loop, your approval is one click in a dialog that quotes the plan:

![The approval dialog in a terminal: it quotes four lines of the plan, names the file the answer approves, and offers Yes and No.](assets/approval-dialog.svg)

One hook holds the session to your approval. After `/banzai:feature` the
file tools write no source file until the plan is approved, and with no
command typed each source change asks you first. A change through the shell
or an MCP tool cannot be stopped beforehand; it is found after the call and
shown to you. Where the hook does not run, `/banzai:feature` asks for your
approval in a question dialog, and nothing is held back. The details are in
[What the hook holds back](#what-the-hook-holds-back).

`/banzai:plan` prepares work for either way: it asks until the request is
settled, writes the requirements and the plan, has an independent reviewer
audit the plan and builds nothing. Then `/banzai:feature <work>` asks you to
approve a plan that was already audited, or `/banzai:auto <work>` builds it.

## What a piece of work leaves behind

Planned work is written down in your project:

```text
documentation/
├── decisions/                decision records
└── work/
    └── 261118-greet-upper-case/
        ├── requirements.md   what must be true when it is done
        ├── plan.md           how it will be built
        ├── report.md         what was built and how it was checked
        └── review.md         what the reviewer found
```

Requirements, plans, decisions, reports and reviews are ordinary Markdown
files, so you can read, diff and commit them with the code. A new session
continues a work from them, and they need no plugin to be read.

- **A spec before the code.** `requirements.md` says what must be true when
  the work is done, and `plan.md` says how it will be built. Each choice the
  model made for you is named: in the approval dialog of `/banzai:feature`,
  which names the costliest and points at the full list when they do not all
  fit, and in the last message of `/banzai:auto` and of `/banzai:plan`.
- **A report after it.** `report.md` says what was built and how it was
  checked.
- **An independent code review.** The reviewer is a subagent with fresh
  context. It gets the files and the commands that show the change, not the
  author's account of it. It has no file-writing tool and is told to change
  nothing, and a review fixes nothing. Every finding is checked again before
  `review.md` is written, and one that cannot be confirmed is dropped.

## How it compares

- **With Claude Code's plan mode:** the plan is a file in your project, your
  approval is bound to that file's content, and it still holds in a new
  session.
- **With letting the agent run on its own:** `/banzai:auto` asks before it
  guesses what users get, has a reviewer with fresh context check the plan
  and the finished change, and tells you which choices it made for you.

## Install

[Quick start](#quick-start) installs Banzai for one project. This section
has the requirements, an install for all your projects, what `setup` does
and the steps for a team.

### Requirements

- Claude Code 2.1.327 or later.
- Node.js 22 or later on your `PATH`. The tests run on Node.js 22, 24 and
  26; older versions are not tested. The hook is plain JavaScript with no
  dependencies. Without Node.js the hook does not run and nothing is held
  back.
- A project in Git. The hook finds changes made through the shell by asking
  Git, so outside Git it sees only changes made with the file tools.
- For `/banzai:gpt-review` and `/banzai:review --with-gpt` only: OpenAI's
  Codex CLI on your `PATH`, logged in with `codex login`. No other command
  uses it.

Banzai was built and checked in the terminal client on macOS, and its tests
also run on Linux. In the desktop app the approval dialog and one full
`/banzai:auto` run were seen to work. The IDE extensions and Windows have
not been checked.

### For all your projects

Add the marketplace as in Quick start, then install with the user scope:

```bash
claude plugin install banzai@parabolic-plugins --scope user
```

With a user install the commands are available in every project, but the
hook acts only in a project that has `documentation/work/`, which `setup`
creates; everywhere else it stays silent.

### What `setup` does

`/banzai:setup` prepares the project once and is safe to run again. It:

- adds `.banzai/` to `.gitignore`;
- enables the plugin and names its marketplace in `.claude/settings.json`;
- creates `documentation/decisions/` and `documentation/work/`;
- offers to record the project's build, test, lint and format commands and a
  size limit for source and test files in your `CLAUDE.md`, or in your
  `AGENTS.md` when there is no `CLAUDE.md`, and asks before it writes them;
- recommends a linter when the project has none, with the commands that
  install and run it and a starting configuration that limits the size of
  a file and the complexity and length of a function. When the project's
  linter lacks such a limit or only warns, it shows the lines that set it;
- shows how to check a dependency rule that your instructions or accepted
  decision records state, such as a layer that imports nothing from
  another, when no check fails on it: the configuration lines and the
  command, with the rule as an error. When your project states no such
  rule, it proposes none.

Apart from the files named above, it installs nothing and changes no
configuration.

### For a team

Commit the files `setup` wrote so that your team shares them. The settings
make the marketplace known to a teammate's Claude Code but install nothing.
Each teammate opens the project in Claude Code once and trusts the folder,
which fetches the marketplace, and then runs one of the install commands
above.

## The commands step by step

### Human in the loop: `/banzai:feature`

1. You type `/banzai:feature` and say what to build.
2. When the request leaves open what users get, the model asks you up to
   three questions, each with the answer it recommends. It decides matters
   of form itself, such as names and messages, and marks each such choice.
3. The model writes `plan.md` in the work's directory. A larger request
   first gets `requirements.md`, and a choice that is costly to reverse gets
   a decision record under `documentation/decisions/`, which you accept in
   chat before the plan is written: one whose undoing would mean moving
   stored data, making users or other systems adapt, reworking many files or
   taking back access or data. The record names the check that fails
   when code leaves the decision (a lint rule, a test, a type, a schema),
   or says "review only" and why; the plan adds a check the project lacks.
4. An approval dialog appears. It quotes the plan's "For approval" section,
   which says what will be built and names each choice the model made for
   you and each sentence it corrected in an accepted decision record, and
   it names the files your answer approves. When the choices do not all fit,
   it names those that would cost the most to change and says where the
   documents list every one.
5. "Yes" approves exactly those files as they are. If one of them changes
   later, the approval ends and the dialog comes again.
6. The model writes the code and the tests, runs the project's checks and
   completes `report.md`. Its last message says what to try by hand and
   which places are worth reading: those where a mistake would be costly
   to reverse.
7. `/banzai:review <work>` starts a reviewer with fresh context and writes
   `review.md`. The reviewer tries each check that a linked decision record
   names; one that is missing or does not fail on a breach is a finding. A
   review fixes nothing; you choose what to fix.

To have the plan checked before you approve it, answer "No" in the dialog
and type `/banzai:review <work>`. On a work that is not built yet, the
reviewer audits the plan against the requirements, the code and the
decision records, and `review.md` records the findings; nothing is
corrected. `/banzai:feature <work>` then corrects the plan for the findings
and asks you again.

When the work is done, your project holds the files shown under
[What a piece of work leaves behind](#what-a-piece-of-work-leaves-behind).

To continue a work in a new session, type `/banzai:feature <work>`. An
approval of unchanged files still holds. The same command builds a work
that `/banzai:plan` prepared: it asks you to approve that plan.

### Human on the loop: `/banzai:auto`

`/banzai:auto <what to build>` is for work you are willing to check after it
is built instead of before. You answer its questions once and come back to a
finished change with a plan, an independent review and a report.

1. The model reads the code. When the work decides something that is costly
   to reverse (a data model, a public API, a new dependency, a security
   boundary), it asks you in the dialog of step 2 if one question settles
   the decision. Otherwise it stops and names `/banzai:feature` instead.
2. When the request leaves open what users get, a question dialog appears,
   once, with up to four questions and a recommended answer for each. After
   it the model asks nothing more and decides the rest itself.
3. The model writes `requirements.md` and `plan.md`. A reviewer that has not
   seen the conversation audits the plan, and the model corrects what it
   confirms.
4. The model writes the code and the tests and completes `report.md`.
5. The reviewer audits the change. The model fixes the blocker and major
   findings it confirms, the reviewer checks once more, and `review.md`
   records what was closed and what is still open.
6. The last message lists what was built, what you decided, what was decided
   for you, the review's result, what to try by hand, the places worth
   reading and the command that shows the change.

No dialog asks you to approve the plan, and the hook holds back no source
change in such a session. Claude Code's own permission prompts still apply:
in its default mode it asks before edits and shell commands. Typing
`/banzai:feature <work>` afterwards asks you to approve that work's plan.

The work leaves `requirements.md`, `plan.md`, `report.md` and `review.md`,
and `review.md` also records the audit of the plan. To continue the work in
a new session, type `/banzai:auto <work>`. The same command builds a work
that `/banzai:plan` prepared, after a new audit of its plan.

### Prepare first: `/banzai:plan`

`/banzai:plan <what to build>` is for a request you want settled before
anything is built. It ends with a plan that an independent reviewer has
audited, and it changes no source file.

1. The model reads the code. When the request is too large for one plan, it
   says so and offers an epic, the first part only, or one plan. For an
   epic it prints a `/banzai:epic start` command with your request and your
   answers, for you to copy.
2. It asks what the request leaves open about what users get, and about
   each choice that is costly to reverse: up to four questions in a dialog,
   each with the answer it recommends, in up to six dialogs. From the third
   dialog to the fifth you can end the questions and have the plan written;
   the sixth is the last. It decides matters of form itself and marks each
   such choice.
3. It writes `requirements.md` and `plan.md`. A choice that is costly to
   reverse first gets a decision record, which you accept.
4. A reviewer that has not seen the conversation audits the plan. The model
   corrects what it confirms and asks you about a finding that needs your
   choice. After a correction that closes a blocker or changes a
   requirement the reviewer checks once more; two audits are the limit.
   `review.md` records the findings. An audit of a large plan can take a
   quarter of an hour: `/banzai:plan --no-audit <what to build>` leaves
   this step out, the last message says so, and `/banzai:review <work>`
   audits the plan when you want it.
5. The last message lists what will be built, what you decided, what was
   decided for you and the audit's result.

Then `/banzai:feature <work>` asks you to approve the plan and builds it,
and `/banzai:auto <work>` builds it with no approval, after a plan audit of
its own; it stops when the earlier audit left a blocker open that your
request does not decide. `/banzai:plan <work> <what to change>` changes the
plan first.

### A second reader: `/banzai:gpt-review`

The reviewer of `/banzai:review` runs on your session's model, usually the
one that wrote the work. `/banzai:gpt-review [work]` asks a model of
another provider: it runs OpenAI's Codex CLI over the same audit lists,
for a finished change or for a plan.

- It needs the Codex CLI on your `PATH`, logged in. The command checks
  both and stops when one is missing. It installs nothing.
- Codex runs under your own login and sends what it reads to OpenAI. Its
  sandbox is read-only: it stops writes, not reads. It applies to the
  shell commands the model runs: in a project you have trusted in Codex,
  the commands of MCP servers run outside it. The brief tells Codex to
  stay in the project and to leave alone the files that Git ignores, and
  the session lists each command in Codex's log that did otherwise.
- The session checks every finding before you see it, says which ones
  `review.md` already has, and holds what Codex says it ran against the
  log. It writes no file and fixes nothing.
- A check that has to write does not run in the sandbox. In a pnpm
  project no `pnpm` command starts there: Codex runs the linter and the
  type check from `node_modules/.bin`, and names the tests as not run.

Type it after `/banzai:review` and before the fixes, and where you can in
a session that did not build the work.

To have both readers at once, type `/banzai:review <work> --with-gpt`. The
plugin's reviewer and Codex then work at the same time, and neither sees
what the other found. The session checks the findings of both, and
`review.md` records them as one review, each finding with who found it.
The verdict counts a finding of either reader. The flag is your consent to
send the project's files to OpenAI, as typing `/banzai:gpt-review` is, and
it needs Codex in the same way: when Codex is missing or not logged in,
the command stops before either reader starts. Without the flag a review
starts no Codex.

### Large work

`/banzai:epic` keeps track of work that is too large for one plan. The work
is split into stages and packages, and each package is then built with its
own `/banzai:feature`, `/banzai:auto` or `/banzai:fix`. Bring your own
plan, or give only the goal: the command asks a few questions, writes the
plan and shows it, and you change it by saying what to change. It keeps the
epic's plan, tracker and log in `documentation/epics/<epic>/` and changes
no source file.

| Mode              | What it does                                                         |
| ----------------- | -------------------------------------------------------------------- |
| `start <subject>` | Stores your plan, or drafts one from your goal and answers.          |
| `next`            | Reports where the epic stands and names the next package to build.   |
| `record <entry>`  | Records a started or finished package, a question or a decision.     |
| `gate <N>`        | Lists what a stage's gate still waits for; you decide if it passed.  |

### When a work is finished

A finished work stays in `documentation/work/`: it is the record of what
was asked, built and checked. No command archives or removes one. A command
opens an old work only when you name it or when an epic's tracker links to
it, and at session start the hook names only the newest ones.

When the directory gets long, delete the works you no longer need. Their
names start with the date, so the oldest come first, and what you committed
stays in Git's history. Two things are worth keeping:

- the decision records. They live in `documentation/decisions/`, apart
  from the works, and later work is planned and checked against them;
- the works of an epic that is still running. Its tracker links to each
  package's work, and `/banzai:epic next` reports a link that leads
  nowhere.

## What the hook holds back

The hook acts in a project: a directory that has `documentation/work/`, with
every directory below it. Everywhere else it stays silent. A session has one
project, the nearest one at or above the directory it started in. A session
started above a project gets that project at its first file write there, or
at its first shell command run inside it, and no call is compared before
that. A second project that the same session reaches is not held.

A Git worktree inside the project, such as one under `.claude/worktrees/`,
is part of the project for a session that did not start in it: to the hook
its documents are source files too, and `/banzai:feature` cannot write a
plan there. So it is when Claude enters a worktree during a session, and in
a worktree session of the desktop app, where Claude Code names the main
checkout as the project. For planned work, start the session in the worktree
with `claude --worktree <name>`, and commit the files `setup` wrote before
that: a worktree without `documentation/work/` counts as the main project.
`/banzai:fix` and `/banzai:auto` are not held back in either case.

Whether Git ignores `.claude/worktrees/` decides what a session whose
project is the main checkout sees of a shell command or an MCP call that
changes a worktree. Without the line in `.gitignore`, the change is reported
under the worktree's directory name, also when another session made it there
in the meantime. With the line, which Claude Code's documentation advises,
the hook sees no such change, the session's own included. A write with a
file tool follows the same rules either way.

To the hook, a source file is every file of the project except the files
under `documentation/` and the `CLAUDE.md` and `AGENTS.md` at its root. So
`package.json`, `.gitignore` and `.claude/settings.json` are source files
too.

- With no command typed, each source change asks you, and "Yes" covers that
  one change.
- After `/banzai:fix`, the session may change source files.
- After `/banzai:auto`, the session may change source files, and a plan
  written in it needs no approval.
- After `/banzai:feature`, the file tools write no source file until the plan
  is approved.
- `/banzai:plan` gives no go-ahead and changes nothing above. Once a file
  tool has written its plan, the session is held to that plan as after
  `/banzai:feature`, unless it started with `/banzai:auto`.
- A source change made through the shell or an MCP tool cannot be stopped
  beforehand. The hook finds it by comparing the project before and after
  the call, and the next shell command or MCP tool call shows you the
  changed files and asks. "No" does not undo the change: revert it yourself.
  Until you accept it, each shell command and each MCP tool call asks again,
  except the desktop app's own task list and summary, and a `Monitor` or
  `PowerShell` call is refused. After you type `/banzai:fix` or
  `/banzai:auto`, the next such call drops the list without asking: in that
  session every source change passes. When the hook cannot compare a call,
  for example because Git fails, it says so with Git's error and asks in the
  same way; a plan can still be approved. The list and the command you typed
  belong to the session. `/clear` starts a new one: it does not ask about
  those changes, and you type the command again.

The approval dialog shows up to five lines of at most 72 characters from the
plan's "For approval" section, and they come first in its text. When the
list of approved files is long, the terminal folds its end out of view. The
desktop app shows about three rows of the text and scrolls the rest.

The hook behaves the same in every permission mode, `bypassPermissions`
included.

In a run with nobody to answer (`claude -p`), every question of the hook is
refused. `/banzai:fix` still works. A plan cannot be approved, a run with no
command typed cannot change a source file with the file tools, and after a
change through the shell is found, the run's later shell and MCP calls are
refused.

When the hook does not run at all, because hooks are switched off or Node.js
is missing, nothing is held back. `/banzai:feature` then says so and asks
you to approve the plan in a question dialog. That approval is not recorded,
and a run with nobody to answer stops before it changes source.

## How it works

Banzai runs no agent loop of its own. It is built from Claude Code's
extension points: skills, a subagent and one hook.

- **Skills.** Each of the eight commands is a skill that only a typed
  command starts. A ninth skill, `audit`, is not a command:
  `/banzai:auto`, `/banzai:plan` and a `/banzai:review` of a plan run it in
  a forked context for their audits.
- **A reviewer agent.** The audits and the reviewer of `/banzai:review` run
  as the plugin's `reviewer` agent, whose tools are `Read`, `Grep`, `Glob`
  and `Bash`. It has no file-writing tool, and it sees none of the
  conversation that produced the work.
- **The gate.** One hook: about 800 lines of plain JavaScript in
  [`plugins/banzai/hooks/`](plugins/banzai/hooks), with no dependencies.
  Claude Code starts it as one process per hook event. It reads the event
  as JSON and answers with at most one JSON object.

What the gate does on each hook event:

- `SessionStart`: gives the model the project's rules and names the newest
  works.
- `UserPromptExpansion`: notes the entry command you typed. A skill the
  model starts raises no such event, so a command counts only when you
  typed it.
- `PreToolUse`: before a file tool, a shell command or an MCP call it gives
  no decision, or answers `ask` or `deny`. It never answers `allow`, so
  Claude Code's own permission rules still apply.
- `PostToolUse`, `PostToolUseFailure`: learns that a call it asked about
  ran, which means you answered "Yes", and compares the project's source
  files with what they held before the call.

**The approval click.** When a plan is ready, the model runs a shell command
that does nothing, `: banzai-request-approval <work>`. The gate answers it
with `ask`; its text quotes the plan's "For approval" lines and lists the
files your answer approves. The approval is recorded only when Claude Code
reports that this same call ran, which happens only after your "Yes". The
question rides on a shell command because that dialog shows a hook's text,
and the dialog of a file write hides it.
([Decision](DECISIONS.md#2026-11-17-the-approval-click-is-the-hooks-answer-to-a-no-op-shell-command))

**An approval means "these bytes".** The record holds the SHA-256 of
`plan.md`, of `requirements.md` when there is one, and of each decision
record the plan links to. It is valid while the same files with the same
hashes are on disk: unchanged files need no second click in a new session,
and a change to any of them ends the approval. Each record is sealed with an
HMAC under a key in the plugin's data directory, and a record without a
valid seal counts as absent.
([Decision](DECISIONS.md#2026-11-17-an-approval-is-bound-to-file-contents-and-kept-in-the-project))

**What the gate cannot stop, it finds.** Claude Code does not say which
files a shell command or an MCP call changed. In a session where a source
change can be held back, the gate takes Git's list of changed and untracked
source files before and after each such call and compares what they hold. A
change it would not have passed is remembered, and the next shell command
or MCP call asks you about it.
([Decision](DECISIONS.md#2026-11-17-shell-and-mcp-changes-are-detected-then-asked-about))

When the gate itself fails before a tool call, it asks or refuses and does
not let the call pass unseen. When the hook does not run at all, nothing is
held back; see [What the hook holds back](#what-the-hook-holds-back).

It is checked in three ways:

- **Tests** drive the gate the way Claude Code does: one process per event,
  with the event on stdin. `npm test` needs no install, and CI runs it on
  Node.js 22, 24 and 26.
- **Evals** in [`plugins/banzai/evals/`](plugins/banzai/evals) run the
  commands in real Claude Code sessions through `claude plugin eval` and
  grade each run by the files and the tool calls it leaves. They need a
  signed-in Claude Code and are not part of CI.
- **[DECISIONS.md](DECISIONS.md)** gives each design choice with its
  reason, what was rejected and what was not checked.

## Disable or uninstall

To work without the hook, disable the plugin:

```bash
claude plugin disable banzai@parabolic-plugins
```

Approval records are kept in `.banzai/approvals/` in the project, outside
Git. Losing them costs one new click per work. Uninstalling the plugin
deletes the hook's data, and approvals made before then no longer count. To
uninstall and keep them, give the scope you installed with, `project` or
`user`:

```bash
claude plugin uninstall banzai@parabolic-plugins --scope project --keep-data
```

## Limits

- The gate stops mistakes, not attacks. It is not a sandbox, and it is not
  protected against a model that works to get around it.
- It does not see changes to files that Git ignores, changes in a project
  outside Git, or changes made after a call returned: by a process the
  command left running, or by a command that runs on in the background,
  where Claude Code can also move a long one by itself.
- It does not find a change made by a shell command or an MCP call that you
  cancel with `Esc` while it runs: Claude Code reports nothing to a hook
  after a cancelled call. Look at `git status` after you cancel one.
- Each shell or MCP call takes about 80 ms longer on a small repository, and
  an estimated 150 ms on one with 7,000 files. After `/banzai:auto`, and
  after `/banzai:fix` while no planned work is attached, the session may
  change source files anyway: the project is not compared, and a call takes
  about 30 ms less on a small repository and about 50 ms less on a large
  one.
- Plan approvals, checks and reviews are no guarantee that a change is
  correct. Read the diff before you commit.
- `/banzai:gpt-review` and `/banzai:review --with-gpt` send the files that
  Codex reads to OpenAI. No other part of the plugin starts Codex.

[DECISIONS.md](DECISIONS.md) gives the reason for each design choice and
what was rejected.

## Community

Report reproducible problems through
[GitHub Issues](https://github.com/Parabolic-Technologies/banzai-claude-plugin/issues).
To contribute, read [Contributing](.github/CONTRIBUTING.md). Report
vulnerabilities through the [security policy](.github/SECURITY.md). Changes
are listed in the
[changelog](CHANGELOG.md).

## Author and license

Owned by **Parabolic Technologies, Inc. ("Parabolic")**.
Created by [Alexander Torosh](https://github.com/alexander-torosh).
Contact: [alexander@parabolic.io](mailto:alexander@parabolic.io).
Source: [Parabolic-Technologies/banzai-claude-plugin](https://github.com/Parabolic-Technologies/banzai-claude-plugin).

Banzai is licensed under the [Apache License, Version 2.0](LICENSE).
See [NOTICE](NOTICE), [third-party information](THIRD_PARTY_NOTICES.md),
[Terms of Use](TERMS_OF_USE.md), and [Names and Logos](TRADEMARKS.md).
Using Banzai does not require open-sourcing your own project. Community
participation follows the [Code of Conduct](.github/CODE_OF_CONDUCT.md).
