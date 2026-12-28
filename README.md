# Banzai

**Spec-driven development for Claude Code: a plan before the code, an
independent review after it, and every document kept in your repository as
Markdown.**

[![License: Apache-2.0](https://img.shields.io/badge/License-Apache--2.0-blue)](LICENSE)

[Quick start](#quick-start) · [Choose a command](#choose-a-command) ·
[One click before the code](#one-click-before-the-code) · [Install](#install) ·
[The commands](#the-commands) · [How it works](#how-it-works) ·
[Limits](#limits)

| An AI coding agent                                             | With Banzai                                                                                                                                         |
| -------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------- |
| starts writing code before you have agreed on what to build.   | It writes a plan first. After `/banzai:feature` it is told to change no source file until you approve the plan.                                     |
| reports on its own change.                                     | A reviewer with fresh context and no file-writing tool checks the change, and after `/banzai:plan` the plan before any code.                        |
| decides things on the way that are gone with the conversation. | Requirements, plan, report and review are Markdown files in your project, and each choice the model made for you is named.                          |
| gets the same supervision for every task.                      | You choose task by task: a small fix with no plan, a plan you approve with one click, or a plan that is audited before you approve it.              |

Banzai is a Claude Code plugin: seven slash commands, written as plain
instructions. It runs no code of its own: no hook, no server, no script.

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

This needs Claude Code 2.1.349 or later and a project in Git.
[Install](#install) covers an install for all your projects, what `setup`
writes and the steps for a team.

A `/banzai:feature` session, shortened:

![A shortened /banzai:feature session in a terminal, in four steps. You type the command and what to build. The model reads the code and writes plan.md. A question quotes the plan, names its file, and offers Approve and Change the plan. After Approve the model changes the code and the tests, runs npm test, writes report.md and names the review command.](assets/feature-demo.svg)

## Choose a command

You type every command yourself. The model can start one only when your
message names it with its slash.

| Command                           | Use it for                                                        |
| --------------------------------- | ----------------------------------------------------------------- |
| `/banzai:setup`                   | Prepare a project, once.                                          |
| `/banzai:fix <what to change>`    | A small, direct change with no plan.                              |
| `/banzai:feature <what to build>` | Planned work: plan, your approval, code, tests, report.           |
| `/banzai:plan <what to build>`    | Prepare planned work: questions, plan, plan audit. No code.       |
| `/banzai:review [work]`           | An independent review of a finished change, or of a plan.         |
| `/banzai:gpt-review [work]`       | A second review by an OpenAI GPT model.                           |
| `/banzai:epic <mode>`             | Work too large for one plan; see [Large work](#large-work).       |

Always type the full name. A bare `/review` or `/plan` is a different
command.

The same choice as a picture, with what happens after you type the command:

[![How to work with Banzai. Four routes by task: /banzai:fix for a small, clear change; /banzai:feature for a clear request worth a plan; /banzai:plan first when the request is still vague; /banzai:epic when it is too large for one plan. Planned work moves from request to plan, your approval, build and an independent review. The documents stay in your repository.](assets/ways-of-working.svg)](assets/ways-of-working.svg)

A *work* is one change with its own directory,
`documentation/work/<work>/`. Its name is the date and the subject, such as
`261118-greet-upper-case`, and that name is what `[work]` stands for.

For example:

```text
/banzai:fix correct the typo in the usage message
/banzai:feature let the greet CLI print the greeting in upper case
/banzai:plan let the greet CLI greet in other languages too
```

## One click before the code

Planned work waits for your approval before the code. It is one click in a
question that quotes the plan:

![A question in a terminal, simplified: it quotes four lines of the plan, names the plan's file, and offers Approve and Change the plan.](assets/approval-dialog.svg)

In a session with no question dialog, the model quotes the same lines in its
reply and ends its turn; your next message approves the plan or changes it.

Your approval is written down in the work's `report.md`: the date, your name
from Git, your words and the Git hash of each file you approved. So it holds
in a new session, on another machine or in a cloud session, as long as those
files are committed and stay the same. When a commit hook or your editor
formats Markdown, add `documentation/` to the formatter's ignore file: a
reformatted plan has to be approved again.

The rule that no source changes before the approval is an instruction to the
model, not a lock. In 30 test sessions on Opus 5.6 it was never broken, 25
of them on a very small project, and nine short test cases each on Sonnet
5.6 and Fable 5.2 did not break it either. When you want a lock, use what
Claude Code has: start in plan mode, or add a permission rule that asks
before `Edit`. Your pull request stays the second gate.

## What a piece of work leaves behind

Planned work is written down in your project:

```text
documentation/
├── decisions/                decision records
└── work/
    └── 261118-greet-upper-case/
        ├── requirements.md   what must be true when it is done
        ├── plan.md           how it will be built
        ├── report.md         your approval, what was built, how it was checked
        └── review.md         what the reviewer found
```

These are ordinary Markdown files, so you can read, diff and commit them
with the code. A new session continues a work from them, and they need no
plugin to be read.

The reviewer is a subagent with fresh context. It gets the files and the
commands that show the change, not the author's account of it. It has no
file-writing tool and is told to change nothing. Every finding is checked
again before `review.md` is written, and one that cannot be confirmed is
dropped.

## How it compares

- **With Claude Code's plan mode:** the plan is a file in your project, your
  approval is recorded with that file's hash, and it still holds in a new
  session.
- **With letting the agent run on its own:** the code waits until you
  approve the plan, each choice the model made for you is
  named, and a reviewer with fresh context checks the finished change when
  you type `/banzai:review`.

## Install

[Quick start](#quick-start) installs Banzai for one project. This section
has the requirements, an install for all your projects, what `setup` does
and the steps for a team.

### Requirements

- Claude Code 2.1.349 or later.
- Git, and a project in Git.
- For `/banzai:gpt-review` and `/banzai:review --with-gpt` only: OpenAI's
  Codex CLI on your `PATH`, logged in with `codex login`. No other command
  uses it.

Banzai was built and checked in the terminal client on macOS. In the VS Code
extension only the question that asks for your approval was checked, with the
extension's new look on: it shows the plan's lines in full. Other IDE
extensions and Windows have not been checked.

### For all your projects

Add the marketplace as in Quick start, then install with the user scope:

```bash
claude plugin install banzai@parabolic-plugins --scope user
```

With a user install the commands are available in every project. Planned
work needs `documentation/work/` there, which `setup` creates.

### In the cloud

A cloud session, a thread of a Claude Code project included, does not load
the plugins you installed on your computer or the marketplace that a
repository's settings name. Add the plugin to your claude.ai account
instead: open [Customize > Plugins](https://claude.ai/customize/plugins),
add the marketplace `Parabolic-Technologies/banzai-claude-plugin` and turn
the plugin on. An account's plugins belong to one organization, so do it in
the one you work in. Sessions you start after that load it.

A cloud thread of a project does not apply the permission rules in a
repository's `.claude/settings.json`, and neither does a cloud session with
several repositories. The rules `setup` offers for secret files, or a rule
that asks before `Edit`, hold nothing there.

### In a thread of a Claude Code project

A command sent as a message in a project's thread arrives as plain text and
does not start by itself. In two threads on a Mac with the plugin installed,
seen on 2026-12-28 with `/banzai:review --with-gpt`, Claude read the command's
`SKILL.md` and followed it. The other commands have not been checked there.

### What `setup` does

`/banzai:setup` prepares the project once and is safe to run again. It:

- enables the plugin and names its marketplace in `.claude/settings.json`;
- creates `documentation/decisions/` and `documentation/work/`;
- offers to record the project's build, test, lint and format commands and a
  size limit for source and test files in your `CLAUDE.md`, or in your
  `AGENTS.md` when there is no `CLAUDE.md`, and asks before it writes them;
- offers `Read` deny rules for the secret files it finds by name, such as
  `.env`, and asks before it adds them to `.claude/settings.json`. Example
  files such as `.env.example` stay readable. See [Limits](#limits) for what
  these rules do not stop.

It also gives advice and writes nothing for it: a linter when the project
has none, the configuration lines that limit the size of a file and the
complexity and length of a function when your linter lacks such a limit or
only warns, and a check for a dependency rule that your instructions or
accepted decision records state.

Apart from the files named above, it installs nothing and changes no
configuration.

### For a team

Commit the files `setup` wrote so that your team shares them. The settings
make the marketplace known to a teammate's Claude Code but install nothing.
Each teammate opens the project in Claude Code once and trusts the folder,
which fetches the marketplace, and then runs one of the install commands
above.

## The commands

### Human in the loop: `/banzai:feature`

1. You type `/banzai:feature` and say what to build.
2. When the request leaves open what users get, the model asks you up to
   three questions, each with the answer it recommends.
3. The model writes `plan.md`; a larger request first gets
   `requirements.md`. A choice that is costly to reverse gets a decision
   record, which you accept in chat before the plan is written. The record
   names the check that fails when code leaves the decision (a lint rule, a
   test, a type, a schema), or says "review only" and why.
4. A question says what will be built, names the costliest choices the model
   made for you and points at the full list when they do not all fit. It
   also names the plan's file.
5. "Approve" approves the plan, its requirements and the decision records it
   links to, as they are. If one of them changes later, the approval ends and
   the question comes again.
6. The model writes the code and the tests, runs the project's checks and
   completes `report.md`.
7. `/banzai:review <work>` starts a reviewer with fresh context and writes
   `review.md`. The reviewer tries each check that a linked decision record
   names; one that is missing or does not fail on a breach is a finding. A
   review fixes nothing; you choose what to fix.

To have the plan checked before you approve it, leave the question unanswered
and type `/banzai:review <work>`. On a work that is not built yet, the
reviewer audits the plan against the requirements, the code and the decision
records, and `review.md` records the findings; nothing is corrected.
`/banzai:feature <work>` then corrects the plan for the findings and asks you
again.

To continue a work in a new session, type `/banzai:feature <work>`. An
approval of unchanged files still holds. The same command builds a work
that `/banzai:plan` prepared: it asks you to approve that plan.

### Prepare first: `/banzai:plan`

`/banzai:plan <what to build>` is for a request you want settled before
anything is built. It asks what the request leaves open about what users
get, and about each choice that is costly to reverse, each question with the
answer it recommends, and writes `requirements.md` and `plan.md`. A reviewer
that has not seen the conversation then audits the plan: the model corrects
what it confirms and asks you about a finding that needs your choice, and
`review.md` records the findings. No source file changes. When the request
is too large for one plan, it says so and offers an epic, the first part
only, or one plan.

- `/banzai:plan --no-audit <what to build>` leaves the audit out, which for
  a large plan can take a quarter of an hour. The last message says so, and
  `/banzai:review <work>` audits the plan when you want it.
- `/banzai:plan <work> <what to change>` changes a plan before it is built.
- `/banzai:feature <work>` asks you to approve the plan and builds it.

### A second reader: `/banzai:gpt-review`

The reviewer of `/banzai:review` runs on your session's model, usually the
one that wrote the work. `/banzai:gpt-review [work]` asks a model of
another provider: it runs OpenAI's Codex CLI over the same audit lists,
for a finished change or for a plan.

- Codex runs under your own login and sends what it reads to OpenAI. Its
  sandbox is read-only: it stops writes, not reads. It applies to the
  shell commands the model runs: in a project you have trusted in Codex,
  the commands of MCP servers run outside it. The brief tells Codex to
  stay in the project and to leave alone the files that Git ignores, and
  the session lists each command in Codex's log that did otherwise.
- The session checks every finding before you see it, says which ones
  `review.md` already has, and holds what Codex says it ran against the
  log. It writes no file and fixes nothing.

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
own `/banzai:feature` or `/banzai:fix`. Bring your own plan, or give only
the goal: the command asks a few questions, writes the plan and shows it,
and you change it by saying what to change. It keeps the epic's plan,
tracker and log in `documentation/epics/<epic>/` and changes no source
file.

| Mode              | What it does                                                         |
| ----------------- | -------------------------------------------------------------------- |
| `start <subject>` | Stores your plan, or drafts one from your goal and answers.          |
| `next`            | Reports where the epic stands and names the next package to build.   |
| `record <entry>`  | Records a started or finished package, a question or a decision.     |
| `gate <N>`        | Lists what a stage's gate still waits for; you decide if it passed.  |

### When a work is finished

A finished work stays in `documentation/work/`: it is the record of what
was asked, built and checked. No command archives or removes one. When the
directory gets long, delete the works you no longer need: what you
committed stays in Git's history. Two things are worth keeping: the
decision records in `documentation/decisions/`, which later work is planned
and checked against, and the works of an epic that is still running, which
its tracker links to.

## How it works

Banzai runs no agent loop and no code of its own. It is built from two of
Claude Code's extension points: skills and a subagent.

- **Skills.** Each of the seven commands is a skill that only a typed
  command starts. An eighth skill, `audit`, is not a command:
  `/banzai:plan` and a `/banzai:review` of a plan run it in a forked
  context for their audits.
- **A reviewer agent.** The audits and the reviewer of `/banzai:review` run
  as the plugin's `reviewer` agent, whose tools are `Read`, `Grep`, `Glob`
  and `Bash`. It has no file-writing tool, and it sees none of the
  conversation that produced the work.

[Evals](plugins/banzai/evals) run the commands in real Claude Code sessions
and grade the files and tool calls each run leaves; they are not part of CI.

## Disable or uninstall

```bash
claude plugin disable banzai@parabolic-plugins
```

To uninstall, give the scope you installed with, `project` or `user`:

```bash
claude plugin uninstall banzai@parabolic-plugins --scope project
```

The documents in your project stay. Version 1 also kept approval records in
`.banzai/` in the project. Nothing reads them any more: you can delete that
directory and its line in `.gitignore`.

## Limits

- Nothing technical holds the model to the plan. The commands are
  instructions, and a model can fail to follow them. Look at `git status`
  when it matters that nothing changed yet.
- With no command typed, the plugin does nothing: Claude Code edits your
  files under its own permission rules.
- Plan approvals, checks and reviews are no guarantee that a change is
  correct. Read the diff before you commit.
- The deny rules that `setup` offers for secret files are Claude Code's
  [permission rules](https://code.claude.com/docs/en/permissions). They cover
  Claude's file tools and the shell commands it recognizes, such as `cat`. A
  script that opens the file itself, or `grep -r` over its directory, still
  reads it. They apply when you start Claude Code in the directory that holds
  `.claude/settings.json`, not in one below it, and not in every cloud
  session (see [In the cloud](#in-the-cloud)). They do not reach Codex.
- Claude Code's sandbox (`/sandbox`) holds those rules for shell commands
  too, so tests that load `.env` can fail in it, and shell commands cannot
  read `.env.example` either. Anthropic says it
  [is not a security boundary](https://code.claude.com/docs/en/sandboxing).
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
