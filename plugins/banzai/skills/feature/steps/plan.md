# Step: plan

`plan.md` says how the work will be built. The developer approves exactly
this file, so it must stand on its own: a reader who has only the plan, the
requirements and the code knows what will change and how it will be checked.

## Document

```markdown
# Plan: <Title>

Requirements: [requirements.md](requirements.md)
Decisions: [0007 Title](../../decisions/0007-title.md)

## For approval

<What will be built, in one line.>
- <A choice you made that the developer did not make.>
- <Amends 0007: what its sentence says now.>

## Goal

<What will be true when the work is done. Without a requirements file, list
the requirements here as R1, R2 ... in a form that can be checked.>

## Approach

<The design in a few paragraphs: what changes where, in order of
dependency, and why this way. Name the existing code the change builds on.>

## Tasks

- T1. <Title>: <what changes, in which files or modules>. Covers R1, R2.
  Check: <the test or command that shows it works>.
- T2. ...

## Verification

<The exact commands that will be run at the end, and any manual check with
its expected result. Take the commands from the project's `CLAUDE.md` or
`AGENTS.md`; where neither names one, take it from the project's own
scripts. Name the source.>

## Out of scope

- <What this work does not do, where a reader could expect it.>

## Needs the developer

- <What only the developer can do or supply: credentials, an external
  setting, a manual step.>
```

The approval dialog shows the developer exactly the lines of "For approval",
so write them for a reader who sees nothing else. A plan has exactly one
such section, and it holds one to five lines of at most 72 characters each,
because the dialog folds a longer text; the hook refuses the approval
request otherwise. Put related choices on one line when there are more than
four, and write "No choices of my own." when there are none. When they
still do not fit, name the choices that would cost the most to change, and
make the last line say where the documents list every one, such as `- All
my choices: the lines tagged (default) in requirements.md.` Put what
matters most in the first line: the desktop app shows about three rows of
the dialog's text without scrolling.

When you change a plan the developer approved before, put a line first that
says what changed since that approval, such as `Changed: retries are capped
at three (review F2).` The dialog shows no difference between two plans, so
this line is how the developer sees it. The lines after it still cover the
whole plan, within the same five.

Leave out the "Requirements" or "Decisions" line and any other section that
would be empty. Link a decision record by its path under `decisions/`, as above:
the approval then covers that record too.

## Rules

- Every requirement and acceptance item maps to at least one task, and every
  task serves a requirement. If one does not, change the plan or ask.
- Tasks are in dependency order. Each is small enough to check on its own.
- Fix the things other code or people will depend on: public names,
  signatures, formats, config keys, error behaviour, migration order. Leave
  private mechanics to the implementation.
- Write no function bodies, no full file tree and no list of every function.
- Plan a check for each behaviour that matters and each regression that
  could plausibly happen. Do not plan one test per requirement, branch or
  helper.
- Use the simplest design that satisfies the requirements and the accepted
  decisions. Add an abstraction or a dependency only for a benefit you can
  name.
- Keep source and test files within the project's size limit: the one its
  `CLAUDE.md` or `AGENTS.md` names, or 500 lines when neither names one.
  When a task would take a file past the limit, or leave a file that is
  already past it longer than it was before the work, the task puts the new
  code in another file, or an earlier task, which serves the same
  requirement, splits the file. Files that a tool generates and data files
  are exempt.
- A new dependency, or a choice listed in the design step, needs an accepted
  decision record before the plan relies on it. Do not repeat a record's
  reasoning in the plan; link it.
- When a linked record names a check that the project lacks, a task adds
  it and "Verification" runs it.
- When the plan finds a choice that belongs to the developer, or conflicts
  with the decision of an accepted record, stop and ask before you finish
  it.
- Do not write task checkboxes. The plan must not change after approval, so
  progress is recorded in `report.md`.
