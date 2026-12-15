# Step: design

A decision record states one technical decision that is costly to reverse:
a data model, a public API, a new dependency, a security boundary, or a
choice that many parts of the code will have to follow. It records the
decision. It does not authorize work; only the developer's approval of the
plan does.

A choice is costly to reverse when undoing it later means moving stored
data, making users or other systems adapt, reworking many files or taking
back access or data that it gave away. Any other choice is cheap (a wait,
a limit, the model a call uses, how one feature picks its input) and gets
no record, however much thought it took: the plan's "For approval" section
names it.

Skip this step when an accepted record already covers the question: the plan
links that record.

## Before writing

- Read `documentation/decisions/README.md` and the records that touch the
  same area. A work that contradicts an accepted one supersedes or amends
  it openly, as "Lifecycle" says; it never ignores it.
- Compare at least two real options against the requirements and the code as
  it is. If you cannot name what would make each option the better one, you
  do not know enough yet: read more or ask the developer.

## Document

Write `documentation/decisions/<NNNN>-<subject>.md`. `NNNN` is the next free
four-digit number in that directory.

```markdown
# <NNNN> <Title>

Status: Proposed · <YYYY-MM-DD>

## Context

<The question, what forces it now, and the constraints.>

## Decision

<What is chosen and what later work must follow, in a few sentences that
code can be checked against.>

Check: <what fails when code leaves the decision by mistake (a lint rule, a
test, a type, a schema), and whether the project has it or the work adds
it; or "review only", and why no check can hold it>.

## Options considered

- <Option>: <why it was not chosen>.

## Consequences

<What becomes easier and what becomes harder.>
```

Keep it to one page. A record holds one decision, and only its "Decision"
section binds later work: the other sections explain it, so what must stay
true is stated there. A value, a version, a wording and the members of a
list (columns, fields, addresses) are details: later work changes them
while the decision stands. Leave them to the code and its tests; one that
the record names is the state of that day. Where later work will add more
of a kind, say what a new one must follow: without that rule the record
reads as closed. Name a check only when a breach made by mistake would
make it fail; it need not stop code written to get past it. "review only"
is a full answer, and a record with no "Check" line reads as such.

## Acceptance

Show the developer the decision and the options you rejected, and ask
whether they accept it. Do not answer for them. A request that leaves the
choice to you asks for your proposal; it does not accept it. The status
becomes Accepted only after the developer has seen this record and said yes.
When nobody can answer, leave the record Proposed, stop before the plan and
say that the record waits for the developer.

- Accepted: change the status line to `Status: Accepted · <date>` and add
  the record to `documentation/decisions/README.md` as
  `- [<NNNN> <Title>](<file>) · Accepted <date>`.
- Changed: rewrite the record and ask again.
- Rejected: delete the record. A status is one of Proposed, Accepted and
  Superseded.

Do this before the plan is written. The approval of the plan covers the
content of every record the plan links to, so a record edited after the
approval ends it.

## Lifecycle

- A plan links only records with status Accepted.
- An accepted record is edited in the two ways below and in no other.
- A changed decision, when the work replaces a choice of the record that is
  costly to reverse: write a new record that names the old one, then set
  the old record's status line to `Status: Superseded by <NNNN> · <date>`
  and update the index. The old body stays as it was.
- An amendment, in every other case: a sentence that is wrong or no longer
  true (a detail, a fact, the "Check" line), or a choice in the record that
  is cheap to undo, even when the work now takes an option the record
  rejected. Correct the sentence in place and add a dated line under
  `## Amendments` at the end of the record: what changed and why. The
  status line stays. Ask nothing: the plan's "For approval" section names
  the amendment in one line, and the approval of the plan accepts it.
- When you cannot tell whether the choice is costly to reverse, supersede.
