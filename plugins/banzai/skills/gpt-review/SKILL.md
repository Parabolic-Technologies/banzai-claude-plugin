---
description: A second review of a finished change or of a plan by an OpenAI model through the Codex CLI; this session checks every finding. It sends the project's files to OpenAI. Typed by the developer only.
argument-hint: "[work directory | paths | git range] [model <name>] [effort <level>]"
disable-model-invocation: true
allowed-tools: Read(/${CLAUDE_PLUGIN_ROOT}/skills/**)
---

# gpt-review

Review: $ARGUMENTS

A second reader from another provider. The Codex CLI runs an OpenAI model
over the lists of the plugin's own audit, and this session checks every
finding before the developer sees it.

It changes no file in the project and writes nothing there. Typing the
command is the developer's consent to send the project's files to OpenAI:
never start it for another reason. One other command runs Codex, by the
steps of this file: `/banzai:review` that the developer typed with
`--with-gpt`.

## 1. Codex

Run `command -v codex` and `codex login status`. When the first prints
nothing, or the second does not say "Logged in", say what is missing, name
`codex login`, and stop. Install nothing and do not log in yourself.

## 2. Scope

- A work directory (a name under `documentation/work/`, or its path) that
  has a `report.md` with more than the section "Approval": review its
  change. With a `plan.md` and no such report: review its plan. With
  neither: say so and stop.
- Paths or a Git range: review that change. There is no work directory.
- No argument: the work this session built or planned, or ask which one.
- `model <name>` in the request adds `-m <name>` to the command, and
  `effort <level>` adds `-c model_reasoning_effort="<level>"`. Without
  them Codex's own configuration decides: name no model yourself.

Look only for which of the files above exist. Do not open the changed
files, the plan or `review.md` now, and run no check: you verify after
Codex has reported.

## 3. Run

Compose the brief from four parts, in this order, with each `<...>` filled
in:

1. the opening under "The brief" below;
2. the line for this kind of review, from the same place;
3. from `${CLAUDE_PLUGIN_ROOT}/skills/audit/SKILL.md`, word for word: the
   paragraph that starts "Read the intent first", then the section `plan`
   or `change` without its heading and without the paragraph about
   `review.md`. For paths or a Git range, leave out the first of the two;
4. the closing.

Pass paths and commands only: no summary of the change, no opinion of it,
nothing from an earlier review.

Make one shell call from the project's root, with the longest timeout the
shell tool allows. A real work takes minutes: when the call may pass the
timeout, run it in the background and wait for it to end.

```bash
dir=$(mktemp -d); start=$(date +%s)
codex exec -s read-only --ephemeral -C "$PWD" -o "$dir/last.md" - > "$dir/log.txt" 2>&1 <<'BRIEF'
<the brief>
BRIEF
echo "exit=$? seconds=$(( $(date +%s) - start )) dir=$dir"
grep -m1 '^model:' "$dir/log.txt"; cat "$dir/last.md"
```

Keep `-s read-only` and `--ephemeral`, and add no flag that widens the
sandbox, trusts the project (`--trust`) or skips an approval. When `last.md`
is missing or empty, show the lines of `log.txt` that start with `ERROR`
(its last 30 lines when there are none), say that Codex returned no review,
and stop: do not review in its place and do not try another model. A model
that the account does not offer ends the run within seconds this way.

Then list the commands Codex ran: `grep -A1 '^exec$' "$dir/log.txt"`. The
sandbox stops writes, not reads, and applies to the model's shell commands
only: in a project trusted in Codex, MCP servers' commands run outside it.
That list shows only the first line of a command, and no file that a search
over the whole project read. So search the whole log too, for paths outside
the project and for the names of the files Git ignores:

```bash
git -c core.quotePath=false ls-files -oi --exclude-standard --directory |
  sed 's|/$||; s|.*/||' | sort -u > "$dir/ignored.txt"
# Now take out the names of installed dependencies and build output.
grep -noFf "$dir/ignored.txt" "$dir/log.txt"
```

Installed dependencies and build output do not count. The names stand
without their directory, because a command run in a subdirectory shows no
more than that. Never print the whole line of a hit: it may hold the secret. Go from the hit's line
number up to the nearest `exec` and read the command there, not its output.
A hit is a read only when that command opened the file, or was a search that
printed a line of it: `grep -noE '<name>:[0-9]+:'` shows that without the
line. A name in the brief, in a list of files or in source code is none.
Where you cannot tell, report it as a possible read and do not count it.

Count each command that read a file Git ignores (`.env`, a key, a
credentials file) or a path outside the project other than Codex's own files
under `~/.codex/`.

Hold what the review says Codex ran against the log: search `log.txt` for
each check the review names as run, failed or refused. A check that the log
does not show was not run, whatever the review says of it: count the checks
that the log shows ending with a result, and name the others under what
Codex did not check. A check that has to write cannot start in the read-only
sandbox: in a pnpm project every `pnpm` command stops at the store's lock,
and a test runner may stop at its own temporary files, while a linter, a
formatter's check and a type check run from `node_modules/.bin`.

## 4. Verify

Check every finding yourself before it reaches the developer: run its
reproduction, or read the code at its location. Codex could not write a
file, so where a reproduction needs a scratch copy or a planted breach,
make it yourself, outside the project. Add no finding of your own.

A finding whose evidence you reproduced is confirmed. That the defect was
there before the change, that it looks harmless, or that `/banzai:review`
passed is no reason to drop it: keep it, and when you tried the base
commit and it behaves the same, mark it `before the change`. You may rate
it differently from Codex: give both severities and the reason in one
line. Drop only a finding whose evidence does not hold, or one that a rule
of the project or of the plugin allows, and name that rule. Say of each
dropped finding why it was dropped.

## 5. Compare and report

When the work directory has a `review.md`, read it now. Mark each confirmed
finding `new`, or `also F<n>` when a finding there names the same defect.

Report in chat only, and fix nothing. Open with one line that says whether
this session built the change or wrote the plan: a session judges findings
against its own work less well, and the developer should know. Then:

- the confirmed findings, worst first by your rating, each in a line or
  two: severity, location, what is wrong, the smallest fix, and its marks;
- the findings you dropped, with the reason;
- what Codex did not check, the checks its review names and its log does
  not show among them;
- the commands that read an ignored file or a path outside the project,
  quoted, and the possible reads, or that the log shows none.

Name the next command in a `text` code block: `/banzai:fix <the findings
to fix>` for a change. For a plan, `/banzai:feature <work> <what to
correct>`, which corrects the plan and asks for the approval again. When
a correction closes a finding you rated `blocker` or changes a
requirement, name `/banzai:plan <work> <what to correct>` instead: it
also has the corrected plan audited, and builds nothing.

End with one line in exactly this shape, so that runs can be counted:

```text
gpt-review tally: <project>/<work or scope> · <change | plan> · <model> · <seconds>s · reported <n> · confirmed <n> blocker <n> major <n> minor · new <n> blocker <n> major <n> minor · dropped <n> · checks run <n> · ignored files read <n> · author session <yes | no>
```

Count the severities as you rated them. `checks run` is the number of the
project's checks that Codex's log shows ending with a result: a check that
the sandbox stopped is not counted. With no `review.md` to compare with,
write `new n/a` in place of the three counts.

## The brief

### Opening

> You review work that you did not do and have not seen being done. Report
> findings and change nothing.
>
> You may read the project's files and run its local checks: the tests,
> linters, type checks and builds that the project's documents name. Stay
> inside this directory. Do not call an external or deployed system, not
> even to read, and do not read credentials, secret files such as `.env`,
> or any other file Git ignores. Installed dependencies and build output
> (`node_modules` and the like) are the exception: they hold no secret,
> and the checks need them. Do not read a `review.md`: your review is
> independent of it. When a claim can be checked only against an external
> system, list it under "Not checked" with the system it needs.
>
> Your sandbox is read-only. When the package manager cannot start in it,
> run the tool that a script names directly from the dependencies' `bin`
> folder, for example `node_modules/.bin/tsc --noEmit`. A check that still
> cannot start because it has to write, as a test runner may, is "not
> run": list it under "Not checked" with the exact command, the line it
> stopped at and what it should print. Where the list below asks for a
> scratch copy or a script outside the project, you cannot write one: give
> its exact steps under "Not checked", and what they should show. Say of a
> check only what you saw: quote the output of a command you ran, and call
> a check you did not run "not run".

### The line for the kind of review

- A plan: "Audit the plan of the work `<work directory>`."
- A change: "Review the finished change of the work `<work directory>`."
- Paths: "Review the change in `<paths>`." A Git range: "Review the change
  that `git diff <range>` shows." Add to either: "There is no work
  directory. Skip the items that need its documents, and name them under
  "Not checked"."

### Closing

> Report findings only, worst first. A finding needs all four: exact
> evidence (a command with its output, or the quoted lines), a location as
> `file:line`, the impact, and the smallest fix. A preference, a style
> remark or a guess is not a finding. Give each finding a severity:
> `blocker` (wrong result, lost data, a security hole, a requirement not
> met), `major` (a defect in a case that will occur) or `minor`. Write each
> one as:
>
> ### <severity> · <summary>
> - Location: `<file>:<line>`
> - Evidence: <command and output, or quoted lines>
> - Impact: <what goes wrong, and for whom>
> - Fix: <the smallest change that closes it>
>
> End with "Not checked:" and what you did not check and why. When you
> find nothing, say what you checked.
