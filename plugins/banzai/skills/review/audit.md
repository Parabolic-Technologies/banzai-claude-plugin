# The audit lists

What a reviewer checks in a plan and in a finished change. A session that
starts a reviewer copies its part from here into the brief.

## The audit of a plan

Start one subagent of the type `banzai:reviewer`, which has a fresh context
and no file-writing tool. Its brief has four parts, in this order:

1. "Audit the plan of the work `documentation/work/<work>/`. Reach your own
   conclusions.";
2. the paragraph below that starts "Read the intent first", word for word;
3. the section `plan` without its heading, word for word;
4. "List the findings, worst first, then what you did not check and why."

Put the text itself in the brief, not the path of this file, and add
nothing: no summary, no opinion, nothing you learned while planning.

Wait for the findings. Where the subagent runs in the background, say in one
line that the audit is running, end the turn, and go on when its report
arrives. Until then the plan is not audited: do not say that it is, and do
not audit it yourself.

## The intent

Read the intent first: the work's `requirements.md`, which opens with the
developer's request, its `plan.md`, the decision records the plan links to,
and the project's `CLAUDE.md` or `AGENTS.md`. A work that `/banzai:feature`
planned may have no `requirements.md`: the plan's Goal then lists the
requirements. Where no document quotes the request, say under what you did
not check that the plan was not held against it.

## `plan`

Nothing is built yet. Audit the plan against the request and the code as it
is. Check its claims by reading the code and by running what the project
already has. Do not build the planned change to try it, in the project or in
a copy: that is the next step's work, and the change audit checks it.

1. Request: the requirements cover what the developer asked for, in the
   developer's own words, and add nothing they did not ask for.
2. Coverage: every requirement and acceptance item maps to a task, every
   task serves a requirement, and each requirement can be checked.
3. Code: what the plan builds on exists and behaves as the plan says. The
   plan reuses what the project already has, and the names, signatures and
   formats it fixes collide with nothing.
4. Choices: each decision tagged `default`, and each choice the plan itself
   makes, is named in the plan's "For approval" section and contradicts
   neither the request, the code nor an accepted decision record. Where
   the choices do not fit into the section's five lines and its last line
   says where the documents list every one, a choice listed there is
   named.
5. Checks: each task has a check that would fail if the behaviour broke, and
   the commands under "Verification" exist in the project. A check that a
   linked record names and the project lacks has a task that adds it.
6. Limits: the work decides nothing that is costly to reverse without an
   accepted decision record or an answer that `requirements.md` tags
   `developer`: a data model (the format or the place of data kept between
   runs included), a public API, a new dependency, a security boundary, or a
   choice that many parts of the code will have to follow. Report such a
   decision as a `blocker` whose summary starts with "Needs the
   developer:", and say what undoing it would take: stored data to move,
   users or other systems to adapt, many files to rework, or access or
   data given away. Without one of these the choice needs no record, and
   item 4 covers it.
7. Size: no task takes a source or test file past the project's size limit
   (the one in `CLAUDE.md` or `AGENTS.md`, or 500 lines when neither names
   one), and none leaves a file that is already past it longer than it was
   before the work. Files that a tool generates and data files are exempt.

For a finding about the plan, the evidence is the quoted lines of the plan
next to the quoted request, requirement or code they conflict with.

## `change`

The work is built. Collect the change from the files that `report.md` lists
and the Git commands that show them: `git diff <base>` with the base commit
that `report.md` names, and `git status --short`. `report.md` holds claims:
check them, do not trust them.

1. Requirements: each one is met, and nothing was built beyond them.
2. Plan: each task is done as approved, and each deviation is reported.
3. Decisions: each linked record is Accepted and the code follows its
   "Decision" section. A check that a record names exists, runs with the
   project's checks and fails on a breach as a developer would write one
   by mistake, tried in a scratch copy. If not, report a `major`. A way
   round the check that has to be written on purpose is no finding; item 5
   covers a trust boundary.
4. Correctness: failure paths, limits, empty and hostile input, concurrent
   use, and what happens when an operation is interrupted.
5. Security: every trust boundary the change touches. Try the forbidden
   thing in a scratch copy or a script outside the project.
6. Tests: they fail when the behaviour breaks, they cover what matters, and
   none was weakened or skipped.
7. Report: its file list and verification claims match what you see. Run
   the local checks again. When it
   records hashes under "Approval", `git hash-object` still gives them for
   `plan.md` and `requirements.md`; if not, the plan changed after the
   developer approved it.
8. Fit: the change reuses what the project already has, adds no unused
   generality and leaves no fact stale in a document, `CLAUDE.md` or
   `AGENTS.md`.
9. Size: the change took no source or test file past the project's size
   limit (the one in `CLAUDE.md` or `AGENTS.md`, or 500 lines when neither
   names one), and left no file that was already past it longer than it was
   before the work. Files that a tool generates and data files are exempt.
   Report either as `major`.

A requirement or a decision that says something never happens (no code
reads a column, no secret reaches a log) is not shown by a search that
finds nothing: a library that selects every column or a value written
whole does it without naming it. Run the code and look at what it does
(the queries it sends, the lines it writes), in a scratch copy or with a
script outside the project. Where you cannot, say under what you did not
check that only a search held it.

When the work directory has a `review.md`, check the findings of its change
reviews first: say for each one whether it is closed or still open, with the
evidence. Its plan audit is background. When the newest of those reviews
has the verdict `pass`, the work is reviewed: check the fixes made since,
and report a new finding only when it is a `blocker` or a `major`. Work
the plan has gained since is audited in full.
