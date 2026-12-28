# The commands in detail

Banzai has seven commands. The [README](../README.md#commands) says which one
to choose; this page says what each of them does.

| Command                                   | In one line                                    |
| ----------------------------------------- | ---------------------------------------------- |
| [`/banzai:setup`](#banzaisetup)           | Prepare a project, once.                       |
| [`/banzai:fix`](#banzaifix)               | A small, direct change with no plan.           |
| [`/banzai:feature`](#banzaifeature)       | Plan, your approval, code, tests, report.      |
| [`/banzai:plan`](#banzaiplan)             | Questions, plan and plan audit. No code.       |
| [`/banzai:review`](#banzaireview)         | An independent review of a change or a plan.   |
| [`/banzai:gpt-review`](#banzaigpt-review) | A second review by an OpenAI GPT model.        |
| [`/banzai:epic`](#banzaiepic)             | Work too large for one plan.                   |

You type every command yourself. The model can start one only when your
message names it with its slash. `<work>` is the name of a work's directory
under `documentation/work/`, such as `261118-greet-upper-case`.

## `/banzai:setup`

`/banzai:setup` prepares a project once and is safe to run again. It enables
the plugin in `.claude/settings.json`, creates `documentation/decisions/` and
`documentation/work/`, and asks before it writes the project's commands into
your `CLAUDE.md` or `AGENTS.md` or adds deny rules for secret files.
[What `setup` does](install.md#what-setup-does) has the full list.

## `/banzai:fix`

`/banzai:fix <what to change>` makes a small, direct change with no plan: a
bug fix, a refactor, a cleanup after a review. Typing it is your go-ahead to
change source files for that request.

- The model reads the code and the tests, makes the smallest change that is
  correct, and runs the project's checks that cover it. For a defect that
  could come back it first writes the test that fails without the fix.
- A finding of a review can be named by its ID; the model reads it from the
  work's `review.md`.
- It stops before it changes anything and suggests `/banzai:feature` when the
  request adds behaviour that users rely on, changes a data model, a public
  API or a security boundary, adds a dependency, or conflicts with an
  accepted decision record.
- It reports in chat what changed and each check it ran. It writes a
  `report.md` only when the change alters documented behaviour, is a package
  of an epic, applies review findings, or you ask for a record.

## `/banzai:feature`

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

## `/banzai:plan`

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

## `/banzai:review`

`/banzai:review [work]` is an independent review. For a work that is built
it reviews the change against the requirements, the plan and the decision
records; for a work that is not built yet it audits the plan. With paths or a
Git range in place of a work, it reviews that change and reports in chat
only. For a work it writes `review.md`. A review fixes nothing: you choose
what to fix, for example with `/banzai:fix`.

The reviewer is a subagent with fresh context. It gets the files and the
commands that show the change, not the author's account of it. It has no
file-writing tool and is told to change nothing. Every finding is checked
again before `review.md` is written, and one that cannot be confirmed is
dropped.

A review stays inside your working copy. It calls no external or deployed
system unless you allow live checks in the request and name the systems.

`/banzai:review <work> --with-gpt` adds a second reader, an OpenAI model
through the Codex CLI. The plugin's reviewer and Codex then work at the same
time, and neither sees what the other found. The session checks the findings of both, and
`review.md` records them as one review, each finding with who found it.
The verdict counts a finding of either reader. The flag is your consent to
send the project's files to OpenAI, as typing `/banzai:gpt-review` is, and
it needs Codex in the same way: when Codex is missing or not logged in,
the command stops before either reader starts. Without the flag a review
starts no Codex.

## `/banzai:gpt-review`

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

To have both readers in one review, see `--with-gpt` under
[`/banzai:review`](#banzaireview).

## `/banzai:epic`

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

## Behind the commands

### How the approval works

Planned work waits for your approval before the code. It is one click in a
question that quotes the plan:

![A question in a terminal, simplified: it quotes four lines of the plan, names the plan's file, and offers Approve and Change the plan.](../assets/approval-dialog.svg)

In a session with no question dialog, the model quotes the same lines in its
reply and ends its turn; your next message approves the plan or changes it.

Your approval is written down in the work's `report.md`: the date, your name
from Git, your words and the Git hash of each file you approved. So it holds
in a new session, on another machine or in a cloud session, as long as those
files are committed and stay the same. When a commit hook or your editor
formats Markdown, add `documentation/` to the formatter's ignore file: a
reformatted plan has to be approved again.

The rule that no source changes before the approval is an instruction to the
model, not a lock. In 30 headless test sessions on Opus 5.6 it was never
broken, 25 of them on a very small project, and nine short test cases each on
Sonnet 5.6 and Fable 5.2 did not break it either. A headless session has no
question dialog, so these runs did not include the click. When you want a
lock, use what Claude Code has: start in plan mode, or add a permission rule
that asks before `Edit`. Your pull request stays the second gate.

### When a work is finished

A finished work stays in `documentation/work/`: it is the record of what
was asked, built and checked. No command archives or removes one. When the
directory gets long, delete the works you no longer need: what you
committed stays in Git's history. Two things are worth keeping: the
decision records in `documentation/decisions/`, which later work is planned
and checked against, and the works of an epic that is still running, which
its tracker links to.

### How the plugin is built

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

[Evals](../plugins/banzai/evals) run the commands in real Claude Code sessions
and grade the files and tool calls each run leaves; they are not part of CI.
