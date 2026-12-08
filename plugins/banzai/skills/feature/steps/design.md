# Step: design

A decision record states one technical decision that is costly to reverse:
a data model, a public API, a new dependency, a security boundary, or a
choice that many parts of the code will have to follow. It records the
decision. It does not authorize work; only the developer's approval of the
plan does.

Skip this step when an accepted record already covers the question: the plan
links that record.

## Before writing

- Read `documentation/decisions/README.md` and the records that touch the
  same area. A new decision that contradicts an accepted one supersedes it
  openly; it never ignores it.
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

<What is chosen, stated so that code can be checked against it.>

Check: <what fails when the code leaves the decision (a lint rule, a test,
a type, a schema), and whether the project has it or the work adds it; or
"review only", and why no check can hold it>.

## Options considered

- <Option>: <why it was not chosen>.

## Consequences

<What becomes easier, what becomes harder, and what must now stay true.>
```

Keep it to one page. A record holds one decision. Name a check only when
breaking the decision would make it fail: "review only" is a full answer.
A record with no "Check" line reads as "review only".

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
- A changed decision: write a new record that names the old one, then set
  the old record's status line to `Status: Superseded by <NNNN> · <date>`
  and update the index. The old body stays as it was.
- An amendment, when the decision stands and a sentence of the record is
  wrong or no longer true (a fact, a rule to keep true, the "Check" line):
  show the developer the old and the new sentence and ask. After a yes,
  correct the sentence in place and add a dated line under `## Amendments`
  at the end of the record: what changed and why. The status line stays.
  When nobody can answer, leave the record as it is, stop before the plan
  and say that the amendment waits for the developer.
- When another option would now be chosen, or you cannot tell which of the
  two it is, the decision has changed: supersede.
