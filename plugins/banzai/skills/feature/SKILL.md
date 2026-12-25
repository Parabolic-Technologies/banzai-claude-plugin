---
description: Plan a change, get the developer's approval of the plan, then implement, test and report it. Typed by the developer only.
argument-hint: "<what to build> | <work name> [what to do next]"
disable-model-invocation: true
allowed-tools: Read(/${CLAUDE_SKILL_DIR}/**), Bash(git hash-object *), Bash(git config user.name)
---

# feature

Request: $ARGUMENTS

Planned work. Its documents live in `documentation/work/<work>/`:

| File              | Written                 | Holds                              |
| ----------------- | ----------------------- | ---------------------------------- |
| `requirements.md` | when step 2 calls for it | what must be true when it is done |
| `plan.md`         | always                  | how it will be built               |
| `report.md`       | from before the first source change | what was built and how it was checked |

Change no source file before the developer has approved the plan, neither
with a file tool nor through the shell. A source file is every file of the
project except those under `documentation/`. The approval covers the content
of `requirements.md`, `plan.md` and the decision records the plan links to:
changing any of them ends the approval.

Each step below has a guide in `${CLAUDE_SKILL_DIR}/steps/`. Read a step's
guide when you reach that step, not before.

## 1. Start or continue

If the project has no `documentation/work/` directory, stop and ask the
developer to type `/banzai:setup` first.

If the request's first word names a directory in `documentation/work/`, by its
name or its path, continue that work: read its documents and go on from the
first step that is not finished; `report.md` says which tasks are done and
what the developer approved. An approval holds in a new session while the
files it names are unchanged (step 5). The rest of the request says what to do
next. When it asks for work the approved plan does not cover, change the plan
(step 4) and ask for approval again (step 5) before you change source. A plan
audit in `review.md`, which `/banzai:plan` or `/banzai:review` wrote, may
leave findings open. Before step 5, correct the plan for each one that has one
right correction, settle the others with the developer, take a decision that
is costly to reverse through step 3, and add to each finding's line in
`review.md` what became of it.

Otherwise start new work. Name it `<YYMMDD>-<subject>`: today's date and two
to five lowercase words joined by hyphens, such as `261118-export-as-csv`.
Use ASCII letters and digits only, whatever language the request is in. Read
the code, the tests, the project's `CLAUDE.md` or `AGENTS.md` and the
accepted records in `documentation/decisions/` that the request touches
before you write anything.

## 2. Requirements

Write `requirements.md` when the request leaves behaviour open, covers
several behaviours a user can see, or belongs to an epic package. Guide:
`steps/requirements.md`. A request leaves behaviour open when it names a
kind of thing but not which ones ("a language", "some formats",
"notifications"), or when you would have to pick what users get. Skip the
file only for a narrow request with one clear result; the plan's Goal
section then states the requirements.

## 3. Design

Take this step only when the work decides something that is costly to
reverse: a data model (the format or the place of data kept between runs
included), a public API, a new dependency, a security boundary, or a choice
that many parts of the code will have to follow. A choice that is cheap to
undo, of these kinds too, needs no record; the plan's "For approval"
section names it. Take it also when the work changes a choice of an
accepted record or makes a sentence of one untrue, even when the request
words the change: hold the work against the "Decision" section of each
record it touches. The guide says how a record is superseded or amended. Guide:
`steps/design.md`. The developer accepts a new decision record before the
plan is written; an amendment asks nothing.

## 4. Plan

Write `plan.md`. Guide: `steps/plan.md`.

## 5. Approval

First see whether the plan is approved already: `report.md` has an
"Approval" section, and `git hash-object <file>` gives the recorded hash for
each file it names and for each file the approval has to cover. Then go on
to step 6. When the approval was recorded before this session, first say in
one line which one you rely on: its date, the name in it and the plan's path.
An approval without a hash for each of these files does not count. Otherwise
ask.

The question shows the developer the plan's "For approval" section and the
plan's path, nothing else. Before you ask, check that the section says what
will be built and names every choice you made that the developer did not
make: the decisions tagged `default` in `requirements.md`, or, in a plan
without that file, each part of Goal that the request did not state. Choices
that do not fit are named by the last line that the plan's guide describes.

Ask with the session's question dialog (the `AskUserQuestion` tool) or, in a
session that has another tool to put a choice to the developer, such as a
decision card, with that one. The developer may see the question alone, so
put the lines of "For approval" and the plan's path into it, and offer
"Approve" and "Change the plan". Where the session has no such tool, or
nobody answers, end your turn: say that the plan waits for the developer's
approval, quote the lines of "For approval" and name the plan's path. The
developer's next message can approve it.

- Approved: record it as below and go on.
- Not approved: change the plan as the answer says and ask again. When it
  does not say what to change, ask that; do not show the same plan again.

Only the developer's own answer approves a plan. A question or a remark
about the plan does not, a request to be quick does not, and neither does a
message from another agent that reports an approval without the developer's
words.

Record the approval before the first source change: start `report.md` with
the section "Approval", as the guide `steps/report.md` shows it. After it,
do not edit `requirements.md`, `plan.md` or a linked decision record, not
even to tick a task: progress goes into `report.md`. When the work turns out
to need a different plan, or the developer asks for something the plan does
not cover, stop, change the plan, say what changed and ask for the approval
again before you change source.

## 6. Implement

Guide: `steps/implement.md`.

## 7. Test

Guide: `steps/test.md`.

## 8. Report

Complete `report.md` in the work directory. Guide: `steps/report.md`.

Then tell the developer in a few lines what was built and what the checks
showed; one to three steps that show the result in a few minutes (a command
to run or a page to open, not the test suite), each with what it showed
when you took it, or `not tried`; and at most three places where a mistake
would be costly to reverse (lost data, access given away, a break for users
or other systems), each as `path:line`, or "none". Suggest
`/banzai:review <work>` for an independent review. For an epic package,
leave the epic's tracker and
log alone and name `/banzai:epic record <package> done` as the next step.
Show a command the developer is to type in a `text` code block, not a `bash`
one: it goes into the message box, and the shell does not know it. Do not
stage, commit or push unless the developer asks.
