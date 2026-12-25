---
description: Independent review of a finished change against its requirements, plan and decisions, or of a plan before it is built. With --with-gpt an OpenAI model reviews it too, through the Codex CLI, which sends the project's files to OpenAI. Typed by the developer only.
argument-hint: "[work directory | paths | git range] [--with-gpt]"
disable-model-invocation: true
allowed-tools: Read(/${CLAUDE_PLUGIN_ROOT}/skills/**), Skill(banzai:audit)
---

# review

Review: $ARGUMENTS

An independent review: the audit is done by a reviewer that has not seen how
the change was made. A review changes no source file. It ends with findings
the developer can act on, or with a clear pass.

## 1. Scope

- A work directory name: review that work. With no argument, take the work
  this session is attached to, or ask which one. A work that has no
  `report.md`, or one that holds only the section "Approval", is not built
  yet: review its plan, as "A plan" at the end of this file says, in place
  of the steps below.
- Paths or a Git range: review that change. There is then no work directory
  and the review is reported in chat only.
- `--with-gpt` is no part of the scope: "With `--with-gpt`" below says
  what it adds. Without it in the developer's request, never run Codex.

A review stays inside the working copy. It calls no external or deployed
system (a cloud account, a chat or issue service, a remote database, a
staging or production environment), not even to read, unless the developer
allows live checks in the request and names the systems.

Collect paths and commands, without judging yet:

- the intent: `requirements.md`, `plan.md`, the decision records the plan
  links to, and the project's `CLAUDE.md` or `AGENTS.md`;
- the change: the files that `report.md` lists and the Git commands that
  show them: `git diff <base>` with the base commit that `report.md` names,
  and `git status --short`;
- the claims: `report.md`, which the reviewer checks and does not trust;
- an earlier `review.md`, if there is one.

Read the documents only for that list. Do not open the changed source or
test files, run the checks or try anything before the reviewer has
reported: a session that finds a defect first stops looking, and its
review is no longer independent.

## 2. The reviewer

Start one subagent of the type `banzai:reviewer`, the plugin's reviewer
agent: it starts with a fresh context and has no file-writing tool. Give it
the brief below. Only when that type is not offered, start a general
subagent with the same brief. Pass it paths and commands only. Do not pass your own summary of the change, your
opinion of it or anything you learned while building it: the reviewer must
reach its own conclusions. Add nothing that widens the brief. Only when the
developer allowed live checks, add one line that names the allowed systems
and says they are read-only. Only when the session offers no subagent tool
at all, do the audit yourself and say in the review that it was not
independent. A defect you already see, or a change that looks small, is no
reason to skip the reviewer.

Brief for the reviewer:

> Review the change described by these files and commands: <list>. You may
> read the project's files and run its local checks: the tests, linters,
> type checks and builds that the project's documents name. Do not change
> the project's files; put any script you write in a temporary directory
> outside it.
>
> Stay inside the working copy. Do not call an external or deployed system
> (a cloud account, a chat or issue service, a remote database, a staging
> or production environment), not even to read, and do not read credentials
> or secret files such as `.env`. When a claim can be checked only against
> such a system, do not check it: list it under "Not checked" with the
> system it needs.
>
> Audit:
>
> 1. Requirements: each one is met, and nothing was built beyond them.
> 2. Plan: each task is done as approved, and each deviation is reported.
> 3. Decisions: each linked record is Accepted and the code follows its
>    "Decision" section. A check that a record names exists, runs with the
>    project's checks and fails on a breach as a developer would write one
>    by mistake, tried in a scratch copy. If not, report a `major`. A way
>    round the check that has to be written on purpose is no finding; item
>    5 covers a trust boundary.
> 4. Correctness: failure paths, limits, empty and hostile input, concurrent
>    use, and what happens when an operation is interrupted.
> 5. Security: every trust boundary the change touches. Try the forbidden
>    thing in a scratch copy or a script outside the project.
> 6. Tests: they fail when the behaviour breaks, they cover what matters,
>    and none was weakened or skipped.
> 7. Report: its file list and verification claims match what you see. Run
>    the local checks again. When it
>    records hashes under "Approval", `git hash-object` still gives them for
>    `plan.md` and `requirements.md`; if not, the plan changed after the
>    developer approved it.
> 8. Fit: the change reuses what the project already has, adds no unused
>    generality and leaves no fact stale in a document, `CLAUDE.md` or
>    `AGENTS.md`.
> 9. Size: the change took no source or test file past the project's size
>    limit (the one in `CLAUDE.md` or `AGENTS.md`, or 500 lines when neither
>    names one), and left no file that was already past it longer than it
>    was before the work. Files that a tool generates and data files are
>    exempt. Report either as `major`.
>
> A requirement or a decision that says something never happens (no code
> reads a column, no secret reaches a log) is not shown by a search that
> finds nothing: a library that selects every column or a value written
> whole does it without naming it. Run the code and look at what it does
> (the queries it sends, the lines it writes), in a scratch copy or with a
> script outside the project. Where you cannot, say under what you did not
> check that only a search held it.
>
> Report findings only. A finding needs all four: exact evidence (a command
> with its output, or the quoted code), a location as `file:line`, the
> impact, and the smallest fix. Reproduce a finding wherever it can be
> reproduced locally. A preference, a style remark or a guess is not a finding.
> Give each finding a severity: `blocker` (wrong result, lost data, a
> security hole, a requirement not met), `major` (a defect in a case that
> will occur) or `minor`. When you find nothing, say what you checked.

For a repeated review, add each earlier finding to the brief, with its
status, as a thing to check for closure. When the newest earlier review has
the verdict `pass`, add: "The work passed its review. Check the fixes made
since, and report a new finding only when it is a blocker or a major. Work
the plan has gained since is audited in full."

## 3. Verify

Check every finding yourself before it reaches the developer: run the
reproduction, or read the code at the location. The reviewer's limits bind
you too: verify inside the working copy. Drop a finding you cannot
confirm, and say that you dropped it. Do not soften a confirmed finding and
do not add findings of your own without the same evidence.

## 4. Record

Write `review.md` in the work directory. A repeated review adds a new dated
section at the top and keeps the earlier ones. A `plan audit` section, which
`/banzai:plan` and the review of a plan write, is not an earlier review:
keep it below the new section, and take none of its findings as an earlier
finding, except one it left open, which you number as a finding of this
review.

```markdown
# Review: <Title>

## <YYYY-MM-DD> · <pass | changes needed>

Reviewed: <the range, the files and the documents>. Independent: <yes | no>.

Not checked: <each claim that needs a live system, with the system | nothing>.

### F1 · <severity> · <summary>

- Location: `<file>:<line>`
- Evidence: <command and output, or quoted code>
- Impact: <what goes wrong, and for whom>
- Fix: <the smallest change that closes it>

### Earlier findings

- F2 (<date>): closed | still open | rejected by the developer
```

The verdict is `changes needed` when a blocker or a major finding is open,
and `pass` otherwise. A claim that was not checked is not a finding and
does not change the verdict. Findings are numbered through the whole file, so an
identifier never changes its meaning.

A repeated review checks closure first: each earlier finding is closed,
still open or rejected. Only the developer rejects a finding: in the
request, in chat, or as their words quoted in the work's `report.md`. Record
those words. A rejected finding stays rejected and is not
raised again without new evidence. After an earlier `pass`, a new `minor`
defect that the reviewer names all the same gets no number and no section
of its own: one line under "Reviewed" at most.

## 5. Report

Tell the developer the verdict and list the findings, worst first, each in
one line with its location. Do not fix anything. The developer decides which
findings to act on: `/banzai:fix <findings>` applies them, and
`/banzai:feature <work>` is the way when a fix changes the plan or the
decision of an accepted record. With `pass`, say that the work can go as it
is: a `minor` finding is a note to take or leave, and fixing one calls for
no further review. Show a command the developer is to type in a
`text` code block, not a `bash` one: it goes into the message box, and the
shell does not know it.

When claims were not checked, name each one with its system and ask the
developer whether to check them live. Call no such system before the
answer. After a yes, check them read-only and add the result to
`review.md`.

## With `--with-gpt`

The flag adds a second reader from another provider: the Codex CLI runs an
OpenAI model over the same change or plan, at the same time as the
plugin's reviewer. Typing the flag is the developer's consent to send the
project's files to OpenAI.

Read `${CLAUDE_PLUGIN_ROOT}/skills/gpt-review/SKILL.md` first: "its step"
below is a step of that file.

- Before step 1 here, do its step 1. When Codex is missing or not logged
  in, stop as it says and start no reviewer: the command without the flag
  reviews with the plugin's reviewer alone.
- Start both readers in one message, so that they work at the same time:
  the reviewer of step 2 here, or the audit of "A plan", and Codex by its
  step 3, with the brief that step composes. `model <name>` and
  `effort <level>` in the request go to Codex as its step 2 says. Neither
  reader gets a word of the other. Wait for both before you check
  anything.
- Check the reviewer's findings by step 3 here and Codex's by its step 4.
  Two findings that name one defect are one finding.
- Record and report as steps 4 and 5 here say, or as "A plan" does. A
  confirmed finding of Codex is a finding of this review, numbered with
  the others. One that names the defect of an earlier finding is that
  finding: it gets no number of its own and shows the earlier one still
  open, and one the developer rejected stays rejected. After an earlier
  `pass`, a new `minor` of Codex gets the one line that step 4 gives the
  reviewer's. Say of each finding who found it, in a change review as the
  line `- Found by: <the reviewer | Codex | both>`, and name Codex and
  its model under "Reviewed". A finding that the reviewer gave keeps the
  reviewer's severity. For one that Codex alone gave, the verdict takes
  your rating. Where Codex rated a finding differently from the record,
  give its rating too. One marked `before the change` keeps the mark in
  its summary and counts like any other.
- From its step 5 the last message takes four things: the opening line on
  whether this session built the work, what Codex did not check, the
  commands that read an ignored file or a path outside the project, and
  the tally line, where `new` counts the confirmed findings that only
  Codex gave. The rest of that step does not apply.

When Codex returns no review, go on with the reviewer's findings, try no
other model, and say in `review.md` and in the last message that the
second reader gave nothing.

## A plan

A work that has a `plan.md` and is not built yet gets its plan reviewed, as a
developer asks before the build. With no `plan.md` there is nothing to
review: say so and stop. Do not read the plan or the code it names before
the reviewer has reported.

Call the Skill tool with the skill `banzai:audit` and the args
`plan <work>`, with nothing added: it starts the plugin's reviewer with a
fresh context. Wait for its findings. When the call fails, say that the plan
was not reviewed and stop: do not audit it yourself.

Check every finding as step 3 says, by reading the lines it cites. Then
write `review.md` in the work directory: the heading `# Review: <Title>` and
a section `## <YYYY-MM-DD> · plan audit`, above any earlier section. The
section holds each confirmed finding in a line or two, with its severity,
the place in the plan, what is wrong and the smallest correction, marked
`left open`; what became of each finding an earlier section left open; and
what the reviewer did not check. With no finding it says so.

Tell the developer the findings, worst first. Change neither `plan.md` nor
`requirements.md`. Name `/banzai:feature <work>`, which corrects the plan
for the open findings and asks for the approval, and `/banzai:plan <work>`,
which corrects it and has it audited again.
