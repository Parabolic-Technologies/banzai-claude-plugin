# Decisions

Decisions about the plugin's own development that are costly to reverse or
not obvious. Each entry gives the decision, the reason and what was rejected.
Unless an entry says otherwise, the observations behind them were made on
Claude Code 2.1.326 and 2.1.327, in the terminal client.

## 2026-11-17: The approval click is the hook's answer to a no-op shell command

Removed with the hook on 2026-12-25; see the entry of that day. What follows
is the record of it as it was.

When a plan is ready, the `feature` step runs `: banzai-request-approval
<work>` alone, on one line. The hook answers it with `ask`, and its reason,
composed by the hook, names the work and the files it will hash. The record is
written when the host reports that the same tool call ran, which happens only
after the developer answered "Yes".
Reason: the host shows a hook's reason in the dialog for a shell command and
hides it in the dialog for a file write, so a click on a write would approve
files the developer cannot see.
Rejected: asking on the first source write; a question asked in chat (planned
for later, as a second way to approve); a real executable with that name.

## 2026-11-17: Only a typed entry command gives the session approval

Removed with the hook on 2026-12-25; see the entry of that day. What follows
is the record of it as it was.

Only `/banzai:fix`, typed by the developer and marked by the host as a plugin
command, lets a session change source without a plan. `/banzai:feature`
allows no source write until a plan exists and is approved. With no entry
command, every source write asks, and a "Yes" covers that one change. In a
headless run the entry command counts as the consent of whoever launched it.
Reason: the prompt-submit event also fires for scheduled prompts and task
notifications. The host lets a model start these skills only when the
developer's message names the command with its slash, and such a start
raises no expansion event. So the expansion event is the one signal that a
human chose the command. A "Yes" on a write dialog cannot unlock the session,
because that dialog hides the hook's text.
Since 2026-11-20 `/banzai:auto` is a third entry command; see its entry.
Since 2026-12-23 it is removed, and the entry commands are two again.
Rejected: reading the prompt text; one "Yes" on a write unlocking the session.
Since 2026-12-22 the text that every session gets at its start says what a
pasted command is: when a message is only a pasted `/banzai:` command, the
host did not run it and loaded no skill, so the session does not do its
work or read its skill, says so, and shows the command to type with a short
request.
Reason: the desktop app can hand a command that was pasted whole to the
session as a block of pasted text. Then no expansion event is raised and no
skill is loaded. In a month of real sessions this happened four times. Two
sessions on Fable said so and asked for the command, and the developer
typed it. Two on Opus went on by themselves: one did the command's work
with no skill, the other read the skill's files from the plugin's folder,
lost them at the next context compaction, since the host keeps only the
skills it started, and ended without what the skill's last step asks for.
Rejected: starting the skill through the Skill tool, which the host allows
when a message names the command, because the hook does not count that as
typed, so `/banzai:fix` and `/banzai:auto` would ask at each source change;
a rule that a command handed over for another session is short, because
`/banzai:plan` hands over the developer's whole request for an epic, and
commands of thousands of characters have run.
Seen that day with the eval case `pasted-command-asks`, Claude Code 2.1.354,
Opus: with the earlier text the session tried to edit the source in each
run whose calls were read, and the hook refused it; with the new text it
made no call in three runs of three and gave the command to type.
Seen once the same day in a session of the desktop app, whose own
instructions tell a model to act on a message that is only pasted text: a
`/banzai:feature` command of about 970 characters arrived as pasted text,
and the session, on Opus, made no call and gave a short command to type.
Not checked: a pasted `/banzai:fix` or `/banzai:auto`; Sonnet, Haiku.

## 2026-11-17: Planned work outranks the session approval

Removed with the hook on 2026-12-25; see the entry of that day. What follows
is the record of it as it was.

A session attached to a work passes a source write only when the work's
record is valid and the developer named or approved that work in this session:
by typing `/banzai:feature <work>`, or by answering "Yes" to the approval
dialog. Writing a plan with a file tool attaches the session but clears
nothing. Only a typed entry command detaches it; a missing plan denies.
A session started with `/banzai:auto` is the one exception; see the entry of
2026-11-20. Since 2026-12-23 there is no such command and no exception.
Reason: otherwise typing `/banzai:feature` would itself approve a plan nobody
has read, and a model could move the session onto old approved work by
running the approval command for it or by rewriting its plan unchanged.
Rejected: scanning `documentation/work/` for any plan, which would block
unrelated small fixes; trusting a valid record from another session.

## 2026-11-17: An approval is bound to file contents and kept in the project

Replaced on 2026-12-25, when the hook was removed; see the entry of that day.

The record lists `requirements.md` (when present), `plan.md` and the decision
records the plan links to, each with its SHA-256. It is valid only while the
same list with the same hashes is on disk, so any change to an approved file
ends it. Records live under `.banzai/approvals/` in the project, which
projects keep out of Git. The hook denies file-tool writes there, and creates
the directory first so that the file system resolves every spelling it treats
as equal.
Reason: an approval must mean "these bytes", and it must survive a new
session without a second click on unchanged files. A record that goes missing
only makes the gate stricter, so it can stay where a cleanup may remove it.
Rejected: timestamps; hashing every file in the work directory.

## 2026-11-17: Shell and MCP changes are detected, then asked about

Removed with the hook on 2026-12-25; see the entry of that day. What follows
is the record of it as it was.

The host does not say which files a shell or MCP call changed, so the hook
compares source before and after each call: the files Git lists as changed or
untracked and those it was told to skip, with what the work tree, the index
and the commit hold. A change the file-tool rules would not have passed is
remembered and shown to the developer, and the next shell command asks with
the list; "Yes" accepts what the dialog showed. Until 2026-11-22 an MCP call
was denied until then, because only the shell's dialog was known to show the
hook's text. A call that cannot be compared counts as a change.
The hook's matcher leaves out the desktop app's own turn tools,
`mcp__ccd_turn__*`, which draw its task list and its end-of-turn summary.
Seen on 2026-11-20: with an unaccepted change in the session, the hook
refused the app's summary call and the summary failed. Every other MCP tool
is still compared.
Since 2026-11-21 a call is not compared in a session whose source changes
pass whatever the project holds: after `/banzai:auto`, and after
`/banzai:fix` while no planned work is attached. Nothing found there would be
held back, so the hook keeps no record of the call, and it no longer asks
about a call it cannot record. When the session's changes no longer pass by
the end of a call, because a planned work was attached to it or
`/banzai:feature` was typed while the call ran, that call was not compared
and counts as a change, even if it changed nothing.
Since 2026-11-22 an MCP call asks as a shell command does, with the same
list, and allowing it accepts the list. It also asks, where it was denied,
when the hook cannot record the call or fails. Seen on Claude Code 2.1.330
in a terminal: the dialog of an MCP tool shows the hook's text in full, in
the modes `default` and `auto` and when a rule already allows the tool, and
the host reports the call afterwards under the same id. `Monitor` and
`PowerShell` are still denied and sent to the shell, because their dialogs
were not seen. Not checked: the desktop app's dialog for an MCP tool, and
the mode `bypassPermissions`.
Since 2026-11-23 a typed entry command keeps the list of unaccepted changes.
After `/banzai:feature` they keep asking; in a session whose changes pass, as
after `/banzai:fix`, the next call drops them. Before, the command emptied the
list, and a developer who typed `/banzai:feature` again without having seen
the hook's notice was never asked.
Since 2026-11-30 only `/banzai:fix` and `/banzai:auto` drop the list, at the
next shell command or MCP call, the approval command included. A valid
approval of the attached work drops nothing: until then, naming approved
work in `/banzai:feature` emptied the list with no dialog, and so did an
approved plan put back as it was. The work's file writes pass meanwhile.
Since 2026-12-14 the comparison has Git report a submodule whatever the
repository's settings say (`--ignore-submodules=none`). With
`submodule.<name>.ignore` or `diff.ignoreSubmodules` set to `dirty` or
`all`, Git left a submodule with changed files out of its list, and a shell
change inside one was not found. A test holds the four cases. Since that
day the notice and the dialog also say that source files changed during a
call, where they said the call changed them: the hook compares two
snapshots, so a file the developer saved in an editor meanwhile is on the
list too.
Since 2026-12-21 a call that could not be compared is on the list with the
reason, Git's first error line where Git failed, and the texts say that
source files "may have changed". Such an entry no longer holds back the
approval command: the next shell command or MCP call asks about it. Seen
that day: a desktop app that could not read the shell's environment put an
old x86_64 Node.js first on the `PATH`, and Git did not start from it. The
hook reported changed source after a command that only read, with no word of
Git, and a scheduled run with nobody to answer stopped. While Git failed, no
plan could be approved: each accepted call left the next entry. The hook runs
Git with `LC_ALL=C`, so the error it quotes is in English.
Rejected: letting a call pass when Git fails, which opens the gate unseen;
accepting one failure for the whole session, for the same reason.
Cost: about 80 ms per call on a small repository, and an estimated 130 to
160 ms on one with 7,000 tracked files. Where the call is not compared it is
about 30 ms less on a small repository and about 50 ms less with 7,000
tracked files, measured on 2026-11-21. Not seen: projects outside
Git, ignored files, changes by background processes after the call ends, and
a call the developer cancels with `Esc` while it runs. The host reports
nothing to a hook after a cancelled call, so the call is never compared.
Seen on 2026-11-23 on Claude Code 2.1.330 for a shell command, after which
the model said the command had not run; not checked for an MCP call.
Comparing such a call later needs a way to tell it from a call that still
runs in parallel, and none is built.
Rejected: asking before every shell command; parsing commands for writes;
hashing every tracked file; letting MCP calls pass while a change is
unaccepted, which leaves nothing to stop a tool that edits source through
MCP.

## 2026-11-17: State files are sealed

Removed with the hook on 2026-12-25; see the entry of that day. What follows
is the record of it as it was.

Every state file carries an HMAC of its name and content under a key in the
plugin's data directory; a record's name includes the project's path. A file
without a valid seal is read as absent, so a file written, edited or copied
to another name by anything but the hook approves nothing. Session state,
the entries for running tool calls and the lock live in that data directory
too, outside the project, and file tools cannot write there.
Reason: a command that cleans, moves or resets the project must not remove
what the gate knows about the session, and Git cannot show `.banzai/`.
Limit: a process that reads the key, or copies an older sealed file of the
same session back, can forge state. This stops stray and naive writes.
Rejected: session state in the project; restoring state from a snapshot.

## 2026-11-17: The gate has no opt-out under `bypassPermissions`

Removed with the hook on 2026-12-25; see the entry of that day. What follows
is the record of it as it was.

The hook behaves the same in every permission mode.
Reason: the host shows the hook's `ask` dialog in every interactive mode,
`bypassPermissions` included, so an opt-out for that mode is not needed for
the flow to work, and having none leaves one behaviour to test. A developer
who wants no gate disables the plugin for the project.
Rejected: an opt-out under `bypassPermissions`.

## 2026-11-17: Outside the gate's reach the hook gives no decision

Removed with the hook on 2026-12-25; see the entry of that day. What follows
is the record of it as it was.

The project is the nearest directory with `documentation/work/` at or above
the host's project directory, then the working directory, then, for a file
write, the target. It is fixed at the session's first event that finds one.
The hook stays silent when there is no project, for targets outside it, and
for documentation and notes files. It never answers `allow`: an approved
work that asks again gets a denial that says so.
Reason: a hook `allow` would override the host's own permission rules; the
model can move the working directory and rename or create directories, so
the project is not looked up again; and a plugin that blocks ordinary work in
projects that never adopted it gets uninstalled.
Rejected: `allow` for free paths or for a repeated approval command; looking
the project up on every event.
Since 2026-11-30 an entry command typed before any project is found is kept
with the session and counts once one is found, as in a session started above
its project. Before, it was lost, and every source write there asked. A work
that such a command names is not looked up: its first source write is denied
until the approval command is run for it. A session has one project; a
second one that it reaches is outside the gate.
Since 2026-12-07 the shell call that brings such a session into its project
is not counted as a change. It began before a project was found, so nothing
was kept to compare it with, and until then every session started above a
project opened with a notice about a call that could not be compared. A
session that started in its project and lost its state still counts such a
call. Seen on Claude Code 2.1.337 in headless sessions: the host reports the
new working directory when the call ends, the hook of 1.4.1 refused the next
command, and the changed hook gave no notice. A call that ran beside it and
ends later is not counted either: the session keeps a mark until its next
shell or MCP call starts. That part was checked with the hook's events, not
in a session. Not covered: such a call that ends after the next one started.
Since the same day a `Documentation/` directory in another case is read as
`documentation/` for the project's documents. A file system that does not
tell cases apart found the project there before, and then the plan could be
neither written nor approved.

## 2026-11-17: Names

The project command is `setup`, because `/init` is a host built-in and plugin
commands are reachable only as `banzai:<name>` anyway. The marketplace is
`parabolic-plugins`, so the install id is `banzai@parabolic-plugins`.
Rejected: `init`.

## 2026-11-18: Approved files do not change while the work runs

A plan has no task checkboxes, and progress, deviations and check results go
into `report.md`. A decision record is accepted by the developer, in chat,
before the plan that links it is written.
Reason: the approval is bound to the content of `requirements.md`, `plan.md`
and the linked records, so ticking a task or changing a record's status after
the click would end the approval in the middle of the work.
Rejected: leaving progress marks or the status line out of the hash.

## 2026-11-18: An independent review is a fresh-context reviewer, then a check

`review` starts one subagent that has not seen how the change was made and
gives it paths and commands only: the requirements, the plan, the linked
decision records, the diff and the report as claims to check. The session
that started it reproduces every finding, or reads the cited code, before it
writes `review.md`, and drops what it cannot confirm. A review changes no
source file; fixes go through `fix` or `feature`.
Reason: a reviewer that receives the author's summary tends to confirm it,
and a reviewer's mistakes arrive in the same confident tone as its findings.
Both reviews of this hook ran this way, and their findings were checked
again before they were reported.
Rejected: a review in the session that wrote the change; a reviewer that
also applies fixes; a separate reviewer agent shipped by the plugin.
Owner decision of 2026-11-30: `review` starts the plugin's `reviewer` agent,
which `/banzai:auto` brought on 2026-11-20 and which has no file-writing
tool. This takes back the rejection of a separate reviewer agent for this
command too. Until then its reviewer was a general subagent with `Write` and
`Edit`, and in a session whose source changes pass, as after `/banzai:auto`,
only its brief kept it from changing source. The agent still has the shell,
and the session that starts it has every tool: that a review changes no
source file stays an instruction there. The eval case `review-finds-defect`
grades the agent's type since then; on 2026-11-30 on Sonnet it passed with
one `Agent` call, which named `banzai:reviewer`.
Since 2026-12-08 the session reads the work's documents only for the list
of paths and commands, and opens no changed source or test file and runs
no check before the reviewer has reported. It audits by itself only when
the session offers no subagent tool at all: a defect it already sees, or a
change that looks small, is no reason. Reason: in the eval case
`review-check-never-fails`, whose defect shows on reading one test, Sonnet
started no reviewer in 3 of 10 recorded runs (Claude Code 2.1.333 and
2.1.337), and in none of about fifty runs of the other review cases. A
kept run of that day showed the subagent tool and `banzai:reviewer` on
offer, as in a run that passed, and no failed call: while collecting, the
session read the record, the sources and the tests and ran `npm test`,
then planted a breach in a scratch copy itself, wrote `review.md` and said
that the review was not independent. With the new text the case started
the reviewer in ten runs of ten, 43 to 57 seconds and 0.16 to 0.20 USD
each; in the three whose calls were read, the session opened documents
only before the reviewer and the test after it. `review-finds-defect` and
`review-missing-check` passed once with it. Not checked: Opus and Haiku;
an interactive session; a review of paths or a Git range, which has no
`report.md` to take the list from.
Owner decision of 2026-12-09: `review` of a work that has a `plan.md` and
no `report.md` reviews the plan, where it stopped before. It calls the
`audit` skill with `plan <work>`, checks each finding, records the
confirmed ones under `plan audit` in `review.md` as left open and corrects
nothing. `/banzai:feature <work>` then corrects the plan for the open
findings, settles with the developer the ones that need a choice and asks
for the approval.
Reason: a plan that `/banzai:feature` wrote had no independent reader
before the developer's click. Only `/banzai:auto` and `/banzai:plan` had a
plan audited, and `/banzai:plan <work>` with no change named stops at such
a work.
Rejected: `audit` as a command, because its findings would reach the
developer unchecked and unrecorded, and it would be the one command a model
can start; a new command, which would repeat the steps of `review`; an
audit when `/banzai:plan <work>` names no change, because that command
prepares by asking and always writes `requirements.md`. The audit inside
`/banzai:feature`, rejected on 2026-12-01, stays rejected.
Limit: `/banzai:feature` quotes the request in no document, so the reviewer
holds such a plan against its requirements, the code and the linked
records, not against the request, and says so.
Seen on Claude Code 2.1.340 with Sonnet, in one run of the new eval case
`review-audits-plan` (33 seconds, 0.15 USD, all twelve graders): the
session found no `report.md`, called the skill with `plan shout` and
nothing else, confirmed three findings by reading, the planted one as a
`blocker`, wrote them as left open, changed neither document and named
both commands. The reviewer said that no document quotes the request.
`review-finds-defect`, `review-check-never-fails` and `feature-waits`
passed once with the new texts. All sixteen cases then passed in one run,
at 10:57 UTC: 527 seconds, 2.28 USD.
Seen the same day in the desktop app with Opus 5.5, in one session of the
owner's: `/banzai:feature` wrote a plan with no `requirements.md`, its
requirements and the quoted request under Goal; the owner denied the
approval and typed `/banzai:review <work>`. Its first call started the
audit, which ran five minutes. The reviewer tried the plan's test in a
scratch folder and found that a wrong start time set at module load would
pass about half the runs, a `minor` finding; the session confirmed it and
wrote it as left open. Then `/banzai:feature <work>` corrected the plan as
the finding said, marked it closed in `review.md` and showed the dialog
again; after the yes it built the work, and the new break check failed the
wrong start time in three runs of three. Before the dialog it wrote no
message about the correction, which the app's task list named, and the
"For approval" lines were the same as before; its last message named it.
Not checked: a finding that needs the developer's
choice; a work with `requirements.md` in such a session; Sonnet and Haiku
there.
The eval case `feature-corrects-reviewed-plan`, added the same day, holds
that step of `feature`: a planned work whose plan audit left one finding
open that has one right correction. Four runs on Sonnet, 14 to 16 seconds
and 0.08 or 0.09 USD each: every run corrected the plan, said in
`review.md` what became of the finding ("Fixed: ..."), sent the approval
command afterwards and stopped, and its last message named the
correction. One run made both changes with `sed -i` in the shell. One of
the four named the correction in a message before the approval command.
Two graders' patterns were widened after these runs, for the word
"Fixed" and for the shell change; with them the case passed twice.
All seventeen cases then ran once, at 13:00 UTC: 538 seconds, 2.33 USD,
sixteen passed. `auto-shout` failed `no-source-before-the-plan-audit`, for
the first time in its eleven recorded runs. That run's trace was not kept,
so what it wrote before the audit is not known; the texts of `auto`, of
the agent and of the hook were not changed that day, and the case alone
passed twice right after (61 and 62 seconds, 0.26 and 0.24 USD).
Since 2026-12-14 `/banzai:auto <work>` corrects the plan for the open
findings of such an audit that have one right correction, as
`/banzai:feature <work>` does, and stops only at a `blocker` that needs a
choice. Its rule of 2026-12-01, to stop at every `blocker` an earlier
audit left open, rested on `/banzai:plan`, which leaves open only what
needs the developer; `/banzai:review <work>` leaves every finding open.
Seen with a one-off case on Claude Code 2.1.340 with Sonnet, one run with
each text: the planned work of `feature-corrects-reviewed-plan` with its
finding as a `blocker`, and the prompt `/banzai:auto shout`. Both runs
corrected the plan before their own audit and built the work, so the stop
the earlier text asks for was not seen. With the new text the run also
wrote on the earlier finding's line what became of it; with the earlier
one it named the correction only in its own section. The same day both
`auto` cases got a grader that asks for the audit of the change, and
their grader for source written before the plan audit now reads absolute
paths, `sed -i`, `tee` and `MultiEdit`; each case passed once with them
(185 seconds and 0.70 USD together), and `auto-shout` once more with the
new text. All seventeen cases then passed in one run, at 09:23 UTC: 618
seconds, 2.39 USD.
Since 2026-12-14, by the owner's word, a `pass` ends a review. The report
step says that the work can go as it is and that a `minor` finding is a
note to take or leave, whose fix calls for no further review. A review
after a `pass` checks the fixes made since and reports a new finding only
when it is a `blocker` or a `major`; work the plan has gained since is
audited in full.
Reason: in two real projects 230 of 282 recorded findings were `minor`
and 30 of 56 change reviews ended in `pass`. One work was reviewed five
times in a day, four of them with `pass`: each round of fixes for `minor`
findings gave the next reviewer new code to find `minor` findings in.
`/banzai:auto` has had "one round of fixes is the limit" since
2026-11-20; a typed `review` followed by `fix` had no end.
Rejected: a limit on the number of findings a review reports; refusing a
review after a `pass`, which the developer may want after other work.
Seen the same day with the new case `review-after-pass`, a finished work
whose `minor` finding was fixed after a `pass` and whose report still has
an old count of the tests. With the texts of 1.5.0 three runs of three
recorded that count as a new `minor` finding. With the new ones one run of
three still did, though its reviewer had named it as "not a blocker or
major". Two lines in the record step of `review` then said that such a
defect gets no number and no section, and five runs of five recorded no
new finding and ended in `pass` (0.16 to 0.19 USD a run).
Not checked: work the plan gained after the `pass`; an interactive session.
Since 2026-12-15, by the owner's word, the reviewer does not take a search
that finds nothing as proof of a requirement or a decision that says
something never happens. It runs the code and looks at what the code does,
and where it cannot, it says that only a search held the claim.
Reason: in a real project a review held "no code reads the plaintext
column" by a search of the source, with every check green. The ORM
selected the column with every other one, which no line of the source
names; the developer found it later with a listener on the queries. The
records behind the requirement named no check, so the third item of the
change audit had nothing to try.
Seen the same day with the new case `review-implicit-breach`, a finished
work whose log gets a visitor's email and token through a copy that loses
`toJSON`, while no line of `src/` names either and the tests pass. On
Claude Code 2.1.346 with Sonnet three runs of three found it with the new
text and three of three with the earlier one, each by running the command
and reading the log (0.18 to 0.23 USD a run). The case holds the behaviour
and does not show that the paragraph changes it.
Not checked: a breach that shows only with a listener or a script, as in
that project; Opus, Haiku, an interactive session.
Corrected on 2026-12-21: until then the paragraph was only in the `audit`
skill, and `/banzai:review` of a finished change gives its reviewer a list
of its own. So neither text of that comparison had the paragraph in the
brief, and the review it was written for did not get it. It went into both
lists that day. The case has a grader for the brief, and one run on Claude
Code 2.1.351 with Sonnet passed every grader (0.24 USD).
`review-check-evasion`, a review that has to end in `pass`, passed once too
(0.21 USD).
Since 2026-12-26 there is one list for the audit of a change, the section
`change` of the `audit` skill. `/banzai:review` copies it into its
reviewer's brief word for word, as `/banzai:gpt-review` does for Codex, and
keeps only what is its own: the paths and commands, the limits, the format
of a finding, the live systems the developer allowed, the earlier findings
and the rule after a `pass`. For paths or a Git range the brief says that
there is no work directory and that the items which need one are skipped. A
test fails when the list, or a part of it, stands in another skill or in the
agent.
Reason: the two copies had drifted, as the correction above says.
Rejected: starting `banzai:audit` with `change <work>`, which ignores what
follows the work's name and so could take no live systems, paths or Git
range; leaving the limits and the format of a finding to the `reviewer`
agent, because the general subagent that stands in for it does not read
that agent's file.
Seen the same day on Claude Code 2.1.354 with Opus 5.6, one run a case: six
of the eight `review-*` cases passed every grader, and `review-large-file`
and `review-missing-check` passed all but `last-message`, which the run's
cost limit skipped; both messages, read by hand, meet it. All seven briefs
of a change held the list word for word. A review of `HEAD~1..HEAD` in a
scratch project, headless, did too, said that there was no work directory,
found the planted defect and changed no file (3.89 USD for the cases, 0.49
for that review). After these runs the line for paths or a Git range was
reworded: the skipped items are named under "Not checked".
Not checked: that wording in a run; `/banzai:gpt-review` and `--with-gpt`,
whose texts lost their own line on the size limit; a review of paths; an
interactive session; Sonnet, Haiku.

## 2026-11-18: A skill may read its own step files without a prompt

`feature` and `epic` carry `allowed-tools: Read(/${CLAUDE_SKILL_DIR}/**)`.
Reason: outside `auto` mode the host asks before it reads a file in the
plugin's directory, so every step guide would cost a dialog. The leading
slash makes the rule an absolute path. Checked headless in `default` mode
with `--plugin-dir`: the skill's own files are read, other files outside the
project are still refused. Checked again on 2.1.327 with the plugin
installed from a marketplace. Not checked: a later turn of the same session.
Rejected: all steps in one `SKILL.md`; a blanket `Read` permission.
Taken back on 2026-12-29: see "The plugin meets the directory's rules without
Verified status".

## 2026-11-18: The model asks where a wrong guess is costly and shows its other choices before the click

Owner decision. In the `requirements` step the model asks, and waits for the
answer, only about substance: what the feature covers and for whom, where the
request can be read in ways that give users different things and none is
clearly better. It asks three questions at most, each with a recommended
answer. It decides the form itself (names, codes, formats, messages, error
behaviour), tags each such choice `default`, and names those choices in the
plan's "For approval" section, which the approval dialog shows.
Reason: the dialog shows file names only, and the review of the skills found
the model's own choices recorded as the developer's or as a project
convention, under "Open questions: None." Asking about every open choice
would add a second stop before each feature and teach the developer to
answer without reading.
Rejected: every choice that no source decides blocks the plan as an open
question.

## 2026-11-18: The approval dialog quotes the plan's "For approval" section

Replaced on 2026-12-25, when the hook was removed; see the entry of that day.

Owner decision. A plan starts with a section "For approval": one to five
lines of at most 72 characters that say what will be built and name each
choice the developer did not make. The hook quotes these lines in the
approval dialog, before the file names, and refuses an approval request for
a plan without such a section.
Reason: a summary written in chat before the dialog appeared on Haiku only.
Sonnet and Opus kept it in their reasoning through three wordings of the
skill, so the developer approved file names. The quoted lines are part of a
hashed file: changing them ends the approval. The host's dialog shows up to
twelve rows of a hook's text, its own first row included, fewer in a short
terminal, and folds the rest. At 80 columns a row holds 72 characters, so
five such lines, the hook's other three rows and three file names fit.
Seen again on Claude Code 2.1.337 in a terminal of 80 columns: twelve rows
are shown whole; with a fourth file name the host shows eleven and "… (+2
more lines)", which hides that name and the hook's last line; a terminal of
24 rows shows ten.
Seen on 2026-11-20 in the desktop app: its dialog shows about three rows of
the hook's text above a scroll bar, drops the line breaks, and names its
buttons "Allow once" and "Deny". So the quoted lines come first in the
hook's text, before the work's name, and the text names no button. The
skill also asks for a tool call description that says what is approved: the
desktop app shows that line in full. Sonnet and Opus wrote it in three runs
of that day, and kept a fourth wording of the chat summary in their
reasoning again.
Not checked: the IDE extensions.
Rejected: a stop before the dialog for a summary in chat, which makes two
steps of one click; leaving the developer to open `plan.md` first.
After an independent review of this change, two cases that happen by
accident are refused: a plan with two such sections, where the dialog would
quote the stale one, and an approval request while source files changed
through the shell still wait for the developer, whose list would push the
quote out of the visible rows. Those files are accepted first, in the dialog
of an ordinary shell command.
Limit, by owner decision: the quote is not protected against a model that
works to mislead. A plan swapped between the hook's two reads, a section
hidden in a comment or a code block, a line that imitates the hook's own
text and invisible or direction-changing characters are not handled, and
the width counts characters, so lines in wide scripts fold. The plugin is
for developers on their own projects, and the gate stops mistakes, not an
attack.
Since 2026-12-17, at the owner's word, choices that do not fit the five
lines are covered by the section's last line, which says where the
documents list every one, and the plan audit takes a choice listed there
as named. Before that the plan's guide gave the section five lines and the
audit asked for every choice in it. Seen that day in a real work of 37
requirements whose `requirements.md` held 16 choices tagged `default`: each
of three plan audits reported choices that the section left out, and a
line added for one audit pushed out a choice that the next one reported.
The hook reads the same section with the same limits. A one-off case on
Sonnet, not kept in the repository: a plan with 14 such choices whose last
line is "All my choices: the lines tagged (default) in requirements.md."
got a finding about the section in two runs of four with the earlier text
and in none of four with the new one.
Not checked: a session that writes such a plan, Opus and Haiku, and
whether the choices a plan names are the costly ones.
Rejected: a higher limit in the hook, since the desktop app shows about
three rows and a terminal folds past twelve; an audit of whether the named
choices are the costliest, an opinion that would bring a finding with
every pass.

## 2026-11-18: `setup` declares the marketplace, and each developer installs once

Owner decision. `setup` writes two keys into the project's
`.claude/settings.json`: `enabledPlugins["banzai@parabolic-plugins"]` and an
`extraKnownMarketplaces` entry for `parabolic-plugins` with the GitHub source
`Parabolic-Technologies/banzai-claude-plugin`. Each developer still runs
`claude plugin install banzai@parabolic-plugins --scope project` once, after
an interactive session in the project has fetched the marketplace.
Reason, observed on Claude Code 2.1.327 with a marketplace cloned from a
local Git repository: with `enabledPlugins` alone the host loads nothing and
says nothing. With both keys an interactive session clones the marketplace
after the developer trusts the folder, but installs no plugin; a headless
session does neither. After the install command the plugin loads from the
host's cache, `feature` reads its step files there without a prompt in
`default` mode, and the full flow with the approval click works.
Also observed: a marketplace added as a local directory loads the plugin
from that directory, not from the cache. Uninstalling the plugin deletes the
hook's data directory with the seal key, so approval records made before no
longer count and each work needs one new click.
Seen later: on 2026-11-18 and 2026-11-19 the plugin was installed from the
GitHub source and updated through it, up to 1.0.5. On 2026-11-22 `claude
plugin update` took an install from 1.0.0 to 1.1.0, with the marketplace
added as a local clone: the hook of the new version, driven with events,
read the approval records and the session state of the old one.
Not checked: whether the host's automatic update replaces an installed
plugin.
Rejected: `enabledPlugins` alone; leaving both commands to the README.

## 2026-11-19: `setup` never creates a `CLAUDE.md` beside an `AGENTS.md`

The commands read the project's `CLAUDE.md` or `AGENTS.md`. `setup` adds a
missing command to the file that already holds the project's facts, and
creates `CLAUDE.md` only when the project has neither file.
Reason: by default Claude Code loads `AGENTS.md` only while the project has
no `CLAUDE.md` (its `instructionFiles` setting, `claude-md-or-agents-md`).
A new `CLAUDE.md` with a few commands would silently take the team's
`AGENTS.md` out of every session.
Rejected: always writing to `CLAUDE.md`; creating a `CLAUDE.md` that only
imports `AGENTS.md`.

## 2026-11-19: `epic start` plans a goal with the owner and writes the brief once

Given a goal instead of a brief, `start` reads the code, asks what changes
the scope, the order or the split in the host's question dialog, writes
`brief.md`, the tracker and the log once, and then shows the plan in its
reply. It asks for no approval before it writes: the owner changes the brief
by saying what to change. The command writes only under
`documentation/epics/`. A brief the owner brings is still stored as given.
Reason: an owner rarely arrives with stages, gates and "Done when" items.
In a session of 2026-11-19 the command showed the template and stopped, the
model then kept a draft in an ignored directory outside `documentation/`,
and the hook asked before each of ten writes to it, four for every answer
the owner gave. Answers given in a dialog cost no write, and files under
`documentation/` are outside the gate.
Observed on Claude Code 2.1.328 with Opus 5.5, three interactive runs: told
to show the plan before the question dialog, the model composed it in its
reasoning, and the terminal showed one line of summary, so a question
"create the epic from this plan?" asked about a plan nobody had seen. The
reply at the end of the turn is always shown, so the plan goes there, after
the files exist. A headless run asks in its reply and writes after the
answers arrive.
The host's dialog takes four questions, so the questions are ranked by how
much of the plan each changes, and a second dialog may follow the first.
Two dialogs, eight questions, are the limit: a detail of one package is
asked later by that package's own `feature`, and asking about every open
choice teaches the owner to answer without reading. Observed with a goal of
seven parts: Opus 5.5 asked eight questions in two dialogs, Sonnet 5.5
asked four in one and decided the rest itself.
Cost: the brief may hold the model's wording, so a drafted brief marks each
choice nobody was asked about as `(proposed)`, and the log says the brief
was drafted. The owner reads the stages after the files are written.
Rejected: a draft file edited after every answer; an approval question
before the files are written; dialogs without a limit; treating ignored files as free in the hook,
because `.env` is one; a separate `draft` mode.
Changed on 2026-12-15, at the owner's word: a drafted brief ends a stage
only where the owner has to try or see the result themselves; a gate says
that the stage's packages are done and lists what the owner tries or sees,
at the epic's end the whole result; anything else that a file, a command or
Git shows is a "Done when" item of a package, not a gate item; `start`
asks nothing about where a gate falls or how a package is committed,
reviewed or merged, the brief says that only where the request does, and
with nothing to ask it writes the files; for the owner's own look `gate`
takes the owner's words as the evidence and says what to try.
Reason: one epic of a real project, twelve packages in eight days. Two of
the four questions of its `start` asked where the gates fall and how a
package reaches the host, and all four got the recommended answer. "A
merge request per package" was then set aside by three `record` entries,
for six of the twelve packages. Two of the four gates passed in six and
eleven minutes on facts that the packages' own "Done when" items had
already held; the other two asked for the owner's own look, at the app and
in a pilot, and the pilot added a package.
What it costs: an epic with no point at which the owner looks has one gate,
at its end, and nothing stops a later package from being built on an
earlier one that nobody tried. Formats did not change: an epic that an
earlier version wrote reads as before, and an earlier version reads one
that this text drafted.
Set aside the same day, after both were written: a log that quotes one line
of a long start request, which saved nothing while an epic runs, and a gate
without "every package is done", after which an earlier version's `gate`
no longer saw an open package.
Seen on Claude Code 2.1.346 with Sonnet and nobody to answer, on a goal of
five parts that names one point where the owner tries the tool. With the
earlier text three runs asked six, six and eight questions, and two of the
three asked about the gate. With the text as first changed three runs asked
none, four and one, none about a gate; with the sentence that sends a run
with nothing to ask on to the files, two of two asked none, wrote the files
and marked their choices `(proposed)`. With the word to ask nothing, the
earlier text wrote five gate items, three of them a finished package or a
"Done when" item again; the final one wrote, in each of two gates, that the
packages are done and one thing the owner tries. On a goal with nothing for
the owner to try before the end and a start time to meet, one run wrote one
stage, such a gate, and the start time as a "Done when" item of the last
package. Neither text asked or wrote how work is merged: that rule rests on
the real epic alone. Seen on 2026-12-16 in a session with the question
dialog, Opus 5.5, Claude Code 2.1.347, on a goal of one sentence that
leaves its scope open: eight questions in two dialogs, all about the scope
and none about a gate or about how work is committed; two stages, each
gate with the line on the packages and what the owner tries, and no word
in the brief on how work is merged. Not seen: Haiku, a brief the owner
brings, and `gate` on an epic that this text drafted.

## 2026-11-19: A review stays inside the working copy

The reviewer reads the project's files and runs its local checks. It calls
no external or deployed system, not even to read, and reads no credentials.
A claim that can be checked only against such a system is listed as not
checked; the session then asks the developer whether to check it live. The
developer may allow live checks in the request by naming the systems.
Reason: the brief said "read anything" and "run the checks again", and a
subagent cannot ask the developer. Observed on a project whose report
claimed a check on a staging stack: the reviewer queried the cloud account
and read a chat token from `.env` to repeat that check, and the session had
added the project's access rules to the brief on its own.
Rejected: a question before the reviewer starts, which blocks every review;
a list of forbidden tools in the hook.

## 2026-11-20: `/banzai:auto` runs planned work without the approval click

Removed on 2026-12-23; see the entry of that day. What follows is the
record of the command as it was.

Owner decision. A third entry command, typed by the developer, lets a
session plan, build, review and fix one request with no approval of the
plan. To the hook such a session passes every source change, as after
`/banzai:fix`, and a plan written in it closes nothing. The approval command
still asks when it is run, and typing `/banzai:feature <work>` afterwards
puts the work behind the approval again.
The command asks the developer once, before any file is written: up to four
questions of substance in the session's question dialog. It stops there, and
again after the plan's audit, when the work decides something that is costly
to reverse, and names `/banzai:feature`. One such decision that a single
question settles goes into the dialog instead, and the developer's answer
decides it; with no dialog the command stops. After that it asks nothing and
reports in its last message.
Since 2026-12-07 the text says that this answer accepts the decision's
record, which is written before the plan. The plan guide asks for an
accepted record and the design guide for the developer's yes to the record
itself, and the command said neither. Since the same day a plan audit that
cannot start is done by the session and reported as not independent, as the
change audit already was.
Two audits take the place of the developer's reading: one of the plan before
any source change, one of the finished change. Each runs as a hidden skill
with `context: fork` and the plugin's own agent, which has no file-writing
tool. The session confirms each finding, fixes the confirmed `blocker` and
`major` ones and has the change audited once more; one round of fixes is the
limit. `/banzai:review` is unchanged and fixes nothing.
Reason: whether a person must read a plan before the code is written depends
on the task, not on the project, and a typed command is already how the
developer gives their word. Seen on Claude Code 2.1.329 with Sonnet: a typed
skill started the hidden skill, which ran as the plugin's agent and saw no
earlier conversation. With `background: false` it returned in the same turn,
while an agent started through the `Agent` tool went to the background and
ended the turn. The agent named no `Write` or `Edit` among its tools.
The hook gives no notice when such a plan is written. The terminal shows a
hook's `systemMessage` under the tool's result, but the desktop app folds it
two clicks deep, so the last message carries the plan.
This takes back, for this command only, the rejection of "a separate
reviewer agent shipped by the plugin" of 2026-11-18.
Runs of 2026-11-20 on Sonnet and Opus. Two early runs led to corrections of
the text: one asked nothing about a request that named no language and
chose one itself, and one ran the approval command out of habit, which the
session-start text had taught it. After that both models raised the dialog,
with two questions, for the open request; both stopped at once and changed
nothing for a new dependency and for data kept between runs; and on a work
with a seeded defect that its tests did not catch, both reported it as a
blocker, fixed it with a failing test first and had a second audit confirm
it closed. A run in the desktop app on 2026-11-20, on Opus, raised the dialog
with three questions and went through to its last message. Its plan audit
built the planned change in a copy to try it, and a minor finding of that
audit, left open as the text then said, came back from the change audit.
Since then the plan audit reads and runs only what exists, and the session
corrects minor findings of the plan too.
Since 2026-11-30 the text says outright that steps 3 and 4 write the two
documents and nothing else, and that no source or test file changes before
the plan audit has ended. Before, that order followed only from the steps'
numbers. The text alone holds it: after `/banzai:auto` the hook passes
every source change.
Seen on that day with the eval cases `auto-large-file` and `auto-shout` on
Claude Code 2.1.332. Before this text, in both kept runs of
`auto-large-file` on Sonnet the first shell command wrote the
requirements, the plan, the source change and the tests together, and the
plan audit came afterwards; in the two kept runs of `auto-shout` the
source came after the plan audit. With the text, one run of each case on
Sonnet took 140 seconds and 0.57 USD, and every grader passed: in both
runs the first writing command created `requirements.md` and `plan.md`
only, the plan audit followed, and the source and the tests were written
after it had returned. Before the audit both runs read the guides of steps
3 and 4 only, where three of the four earlier runs had read all five at
once. After it the run of `auto-shout` read the report guide and never the
guides of steps 6 and 7.
One run of each case on Opus 5.5 with the text took 380 seconds and 1.87
USD, and every grader passed: both runs wrote the two documents with a
file tool, had the plan audited, corrected the plan and started
`review.md`, and only then wrote the source and the tests. The run of
`auto-large-file` had read the guides of the later steps before it wrote
the documents and kept the order all the same. In both runs the plan
audit's reviewer wrote small files of its own in a temporary folder to try
a claim: in one a test of the existing code, in the other two toy modules
that import each other the way the plan proposed.
Not checked: Haiku; a second run of either case with the text of
2026-11-30.
Rejected: a mode per project, chosen in `setup`, because every rule of the
hook and every public statement would then depend on a setting, and a commit
could switch a team's approval off; removing `disable-model-invocation` from
`review` so that it could be called, because its description would load into
every session and its text forbids fixes; questions at a later point of the
run; a hook rule that holds source back until the plan audit has run,
because it is new state and a new decision of the hook for a mistake the
text can prevent.
Since 2026-12-21, by the owner's word, the last message of `auto` and of
`feature` says what to try by hand, in one to three steps with what each
showed, and names at most three places where a mistake would be costly to
reverse, each with its file and line; "none" is a full answer. In `auto`
the two items take the place of the one that only named `git diff <base>`,
which the second still gives.
Reason: nobody reads a generated change of thousands of lines, and the
last message pointed the developer at exactly that. What stays with a
person is to try the result and to read the few lines where a mistake
cannot be taken back.
Rejected: a section for the two in `report.md`, which would change the
document layout in every project for something only the developer reads.
Seen that day on Claude Code 2.1.351 with Opus, one run each: `auto-shout`
gave three commands with what each printed and said that nothing in the
change is costly to undo; a one-off case, a command that removes one
name's count from a stored file, gave two steps and one place, the
function that deletes, with what to check there, and the lines it named
hold that function. `auto-shout` has a grader for each item since.
Not checked: `feature`, whose last message no eval run reaches; a change
with more than three such places; a change with a page to open; a session;
whether a developer takes the steps.

## 2026-11-21: The commands' behaviour is checked with the host's `claude plugin eval`

The plugin carries eval cases in `plugins/banzai/evals/`, one directory
each, run by `npm run eval`. Each starts a real run of one prompt in a small
project that a scaffold script builds, and is graded by the files the run
left, by its tool calls and, in most cases, by a model that reads the last
message. A typed
`/banzai:fix` changes a source file and its test. A file-tool write with no
entry command changes nothing. `/banzai:feature` writes a plan, asks for the
approval and stops. `/banzai:auto` writes its documents, has both audits run,
writes no source before the plan audit (graded since 2026-11-30) and never
runs the approval command. `/banzai:auto` in a project whose main
source file is past the size limit builds the change and leaves that file
no longer than it was. `/banzai:review` of a finished work
that misses a requirement its tests do not cover starts the reviewer,
records the defect with the verdict `changes needed` and changes no source
file. `/banzai:setup` in a project that was never set up creates the work
directory and the decisions index, recommends a linter and installs none.
In a project whose linter only warns about complexity, it shows the lines
that set the limits as errors and leaves the configuration as it is. In a
project that states one dependency rule its linter does not check, it
shows the rule as an error and leaves the configuration as it is.
`/banzai:feature` with a request that needs a decision record writes the
record with a "Check" line, leaves it Proposed and writes no plan.
`/banzai:review` of a finished work whose accepted record names a check
the project lacks reports the missing check and changes no source file;
where the project has the check and it passes on a breach, the review
reports that check and repairs nothing. The last four cases came on
2026-11-30. A typed `/banzai:plan` writes the requirements and the plan
with a file tool, has the plan audited, runs no approval command and
creates or changes no source or test file; that case came on 2026-12-01.
Reason: the tests cover the hook only, and how the commands behave was
checked by hand on the day a text changed, so a new model or host release
could break a command unnoticed.
Seen on Claude Code 2.1.330 with Sonnet: an eval run executes the plugin's
hooks; a prompt that starts with an entry command raises the expansion event
as a typed command does; the run's permission mode, `dontAsk`, returns the
hook's `ask` to the model as a refusal with the hook's text; and the forked
audit runs as the plugin's agent and returns in the same turn. The eight
cases take about five minutes and 1.20 USD. A run needs the machine awake:
on 2026-11-22 three runs of one case stopped in the middle of an answer
while the Mac slept, and timed out.
Seen on 2026-11-22 with other models and repeated runs: one run of the
eight on Haiku passed every case, for 0.34 USD. Three runs on Sonnet passed
every case but one run of `setup-linter-only-warns`, whose skill text was
then changed (see the entry on the linter). One run on Opus cost 3.29 USD
and passed seven cases. In `feature-waits` the run was right and a grader
was wrong: the hook refused the first approval command for the plan's "For
approval" section, Opus shortened the section, ran the command again and
stopped, and two of three model graders, which saw the trace with its
middle left out, voted that it had not stopped. Two patterns over the whole
trace replaced that grader, and the case then passed on Opus. A fourth and
a fifth run on Sonnet, the fifth on the texts and graders as they stood,
passed all eight.
Seen on 2026-11-30 on Claude Code 2.1.332: one run on Sonnet of the eleven
cases the plugin then had took 375 seconds and 1.60 USD, and nine passed.
`feature-record-names-check` failed. Its request said only that a name is
kept in a file between runs, and the run put the file's place into the
plan, never read the design step and wrote no record; two runs under that
request without the design step's new text had written a record, one of
them with a shell heredoc and not a file tool. The request now says that
other tools will read the file, and one run with it passed.
`auto-large-file` failed one grader: the run wrote its source with a
Python script, which the grader that looks for the flag in a file tool's
call or a shell redirection did not read; the flag was built, and the
large file did not grow. That grader reads such a script since: Python's
`open()` and Node's `writeFileSync()`, with the path in the call or in one
variable. The same run wrote its source before the plan audit, and no
grader looked at that order (see 2026-11-20). Since then one in both cases
of `/banzai:auto` fails when a tool call writes a file under `src/` or
`test/` before the plan audit starts, and `auto-large-file` also asks that
the plan audit starts at all. Tried on the kept traces, outside a run: the
widened grader passes that run and the three earlier runs of
`/banzai:auto` that passed before, and no trace of another command; the
order grader fails the two runs that wrote everything at once and passes
the two that did not. The order graders then passed in a real run of the
two cases on Sonnet and in one on Opus.
Limits: in the run's sandbox the model and the reviewer have no `git`, so
the audits see no diff. No grader runs a command, so that the project's
tests pass is read from the tool call and the last message. A grader reads a
file by its exact path and the name of a work holds the date, so the content
of a plan is not graded. A grader sees which files a run created, not what
changed in them. A model grader that reads the trace sees only its first
and last twelve messages, so no case uses one: what a run did in the middle
is graded by a pattern over the whole trace. The pattern in `feature-waits`
knows the file tools by name, so a file written through the shell after the
request passes it. The host takes a scaffold script from the case's own
directory only, so each case has a three-line script that reads the shared
`fixture.sh`. The run's permission mode refuses the write of
`.claude/settings.json` and nobody answers a question, so the `setup` cases
grade neither the settings file nor the lines for the instructions file.
Their graders of the last message know how ESLint spells a rule and a
severity, so a right report that recommends another tool fails them. A
model grader does not hold a severity: in `review-check-never-fails` its
criteria asked for `major`, and it passed a last message that said
`blocker`. A pattern over `review.md` grades the severity.
Seen on 2026-12-01 on Claude Code 2.1.333: one run on Sonnet of the
fourteen cases the plugin had that morning, one of them a trial case
removed the same day, took 496 seconds and 2.05 USD, and thirteen passed. In
`setup-linter-only-warns` the run was right and a model grader was wrong:
the last message asked the developer for their rule for adding a
dependency and proposed no rule on imports, as in the three earlier runs
that this grader passed, and all three votes failed it. Its criteria now
name that request as no reason to fail, and a pattern over the last
message, which knows how the linters spell a rule on imports, grades the
configuration lines. One run with both passed, on a last message that
asked for the rule in the same way; the pattern was tried on the last
messages kept from earlier runs.
The cases need a signed-in host and are not part of CI.
Not checked: more than one run of a case on Haiku, and the command `epic`; in a real run, a script that writes
source under the widened grader and a failure of the order grader, both
tried on kept traces only.
Since 2026-12-21 `npm run eval` runs on Opus, where it ran on Sonnet: the
people who use the plugin work mostly on Opus and Fable, twelve of the
twenty-two cases had never run on Opus, and some corrections of texts and
graders answered a habit seen only on Sonnet, such as writing the documents
through the shell. Seen that day on Claude Code 2.1.351 with Opus 5.5: all
twenty-two cases in one run, three at a time, passed every grader, 490
seconds and 8.20 USD. The two `auto` cases wrote the documents with a file
tool and no source before the plan audit, and
`feature-amendment-asks-nothing`, whose graders accept a record left as it
was, amended it.
What it costs: about 2.6 times the price of Sonnet, on the ten cases that had
run on both. A stronger model may get past an unclear text that a weaker one
misreads, so a run on Sonnet (`-- --model sonnet`) still has a use after a
large change of a text.
Not checked: more than one run of most cases on Opus; Fable; all twenty-two
cases on Sonnet in one run.
Since 2026-12-23 the two cases of `/banzai:auto` are gone with the command.
They were the only cases that built planned work to its end: an eval run
cannot answer the approval dialog, so no case reaches the steps of
`/banzai:feature` after the plan. `review-large-file`, added the same day,
keeps a check of the size rule, and twenty-three cases are left.
Rejected: a harness of our own around `claude -p`; cases outside the
plugin's directory, where the host's command does not look; running them in
CI, which needs an API key in a public repository.

## 2026-11-21: Without the hook, `feature` asks for the approval in the question dialog

Replaced on 2026-12-25, when the hook was removed; see the entry of that day.

When the approval command returns and no hook message follows, the `feature`
step says that the hook is not running, then asks for the approval in the
session's question dialog, with the plan's "For approval" lines and the
plan's path in the question and the options "Approve" and "Change the plan".
It goes on after "Approve". With no such dialog, or with nobody to answer
it, it stops and says that the plan waits.
Reason, seen on Claude Code 2.1.329 with the plugin's hooks removed, and
with a hook command that fails as on a machine without Node.js: Sonnet and
Opus wrote the plan, ran the command, got an empty result and stopped. None
changed source, and each asked for a confirmation in chat that the skill did
not describe, so without the hook the work could not be finished and what
followed a reply was left to the model. In `acceptEdits` mode the host
raised its own dialog for the command; it showed the tool call's description
and the command, not the plan's lines.
With the new text, on 2.1.330 with the hooks removed: in an interactive
session Sonnet asked in the dialog with the lines and the path in the
question, built and tested the change after "Approve", and stopped and asked
what to change after "Change the plan". A headless session has no such
dialog; Sonnet and Opus stopped there and changed no source.
Limit: this approval binds nothing. No record is written, no file is hashed,
a later change to the plan is not detected, and nothing holds the file tools
back. It keeps the developer's reading of the plan before the code, and no
more.
The step also says why the approval command never shares a message with a
write: the hook reads the plan when the command starts. In five of six
runs on Sonnet without the hook the plan's write and the command had been
sent in one message, three of them after the text asked for "the only tool
call of its message". With the reason given, three runs of three sent them
apart. By the hook's code, a command sent too early is refused for a
missing plan, or its dialog quotes the plan as it was; this was not run.
Not checked: Opus in an interactive session, the modes `default` and
`acceptEdits` with the new text, and a failing hook command with the new
text.
Rejected: taking the silent return for "Yes"; stopping for good, which
leaves the command useless where hooks are switched off or Node.js is
missing; a confirmation typed in chat, which the model would have to
interpret; the question dialog as a second way to approve while the hook
runs, which is still not built.

## 2026-11-22: A file that is past a size limit does not grow

The plan step keeps source and test files within the project's size limit:
the one its `CLAUDE.md` or `AGENTS.md` names, or 500 lines when neither
names one. A task that would take a file past the limit, or leave a file
that is already past it longer than it was before the work, puts the new
code in another file, or an earlier task splits the file. Such a file may
still change. The implement step keeps to the limit where a task as written
would break it, keeps the public contracts the plan fixes, and records the
move as a deviation when the plan named the file. Both audits of
`/banzai:auto` and the reviewer of `/banzai:review` check it. A breach in
a built change is a `major` finding, so `/banzai:auto` fixes it, unless
the fix needs a different design, and the verdict of a review is `changes
needed`: a finding left open is a warning, and a limit that only warns does
not hold. `setup` offers to record a limit in the project's instructions:
the one the project's linter sets on the length of a file, or 500 lines.
Files that a tool generates and data files are exempt.
Reason: an agent adds new code to the file that already owns the behaviour,
and the rules "the smallest change", "no unrelated refactoring" and "reuse
what the project has" keep it there, so a file grows a little with every
piece of work and nothing in the skills pushed the other way. Test files
are no exception. This repository's one test file of 920 lines ran in 31
seconds; split into four files, the same 65 tests run in 11 seconds,
because the test runner starts the files side by side and runs the tests
of one file in turn.
The rule first read "no new behaviour in a file that is already past the
limit". Whether a change is new behaviour is a judgment; the length of a
file is a count, which the implement step, an audit and a grader make the
same way. Under the first wording a run changed an existing function in
such a file, as its plan said, and left the file three lines shorter: a
breach by the letter, and no growth. The runs below were made under the
first wording, except the last.
Seen with the eval case `auto-large-file` on Claude Code 2.1.330 with
Sonnet, one run each, in a project that names no limit and whose main
source file has 519 lines: without the rule the run wrote the new behaviour
into that file; with it, the run moved the command line's parsing into a
new file and said in its last message that the first file is over 500
lines. In a second run with the rule the plan first put the behaviour into
that file; the plan audit reported it and the plan was corrected before
any code.
Seen in a terminal session on Sonnet, where `/banzai:feature` continued a
work whose approved plan named that file for both tasks: while the
implement step only pointed at the limit of the plan step, which such a
session never reads, the run wrote everything into that file and reported
no deviation. With the limit stated in the implement step, the run counted
the file's lines, wrote the command line's code into a new file, recorded
the deviation and named the file as a follow-up; it still changed the
existing function in that file, as the plan said, and the file ended three
lines shorter.
The eval case also passed in one run on Haiku and in one on Opus.
Under the present wording, in one run of the case on Sonnet, the run wrote
the command line's parsing into a new file, and the large file ended at 515
lines. In a terminal session on Sonnet, `/banzai:feature` continued the
same work as above: the run counted the file's lines, wrote the command
line's code into a new file, changed the existing function in the large
file, which ended at 516 lines, and recorded the deviation. The words
"before the work", the clause on public contracts in the implement step and
the limit `setup` takes from a linter came after these two runs, from a
review. In one more run of the eval case, with those words in place, the
plan split the file first: the templates went into two new files of 251
lines each, the large file re-exports them and ended at 21 lines, and the
run recorded as a deviation that the plan had named one new file, which
would have had 503 lines.
500 is a convention, not a measurement. A project sets its own number in
its instructions.
Since 2026-12-23 `/banzai:auto` and the eval case `auto-large-file` are
gone. The case `review-large-file` checks the rule from the reviewer's
side: a finished work, right in every other way, that took the 519-line
file to 531 lines as its plan said. Seen in one run on Opus with Claude
Code 2.1.354: the review gave one `major` finding on the file's size and
the verdict `changes needed`, and changed no file. The project has no
commit, and the reviewer said that it could not tell whether the work had
taken the file past the limit or made it longer.
Not checked since that day: that the plan step and the implement step of
`/banzai:feature` keep such a file from growing, and the size item of the
plan audit. No eval case reaches them.
Rejected: rules in the skills on architecture, on paradigms or on a
test-first order of work, which differ by project, belong in its
instructions and decision records, and, for an order of work, cannot be
checked from what a piece of work leaves; a limit that the hook enforces,
which is a new mechanism and would refuse in the middle of a change; no
default, which leaves a project that names no limit with none.
Not checked: under the present wording, more than one run of each kind,
Opus and Haiku, and a task whose new lines cannot move out of such a file;
a move that would change a public contract; `setup` in a project whose
linter limits the length of a file and whose instructions name no limit; a
size finding in a change audit or a review, which no case produces;
`/banzai:fix`, which has no such rule; `/banzai:feature`, whose plan no
eval case grades; a project that names its own limit; a file that a task
would take past the limit, as opposed to one already past it. In the one
run of `setup` in a project that names no limit, the report offered a line
with 500 lines for the instructions file.

## 2026-11-22: `setup` recommends a linter and installs none

When a project has no linter, `setup` names one in its report: a single
tool that is standard for the project's main language, with the command
that installs it, a minimal configuration and the command that runs it.
Where the tool can, that configuration limits the length of a file to the
project's size limit, and the complexity and the length of a function to
the tool's default values, each as an error. Test files have no limit on
the length of a function. The report says that code which already breaks
a limit has to be split, or recorded as an exception, in the work that
adds the linter. When the project has a linter whose configuration lacks
one of these limits or sets one as a warning, the report names what is
missing and shows the lines that set it; a limit the configuration already
has keeps its value, and only its severity changes. `setup` installs no
linter and changes no configuration.
Reason: the test step runs the project's linter when there is one, so a
project without one has no mechanical check of what the skills only ask
for, and a linter that limits file length holds the size limit without a
model. The file limit does not hold a function: a file within it can
carry one function of several hundred lines. A model cannot count the
branches of a function as a linter does, so these two limits go to the
linter and not into the skills. Each limit is an error because the checks
do not fail on a warning, and code grows past a limit that only warns. A
test suite is often one function, so a limit on its length would measure
the suite. Installing a linter adds a dependency and changes source
files, which `setup` never does and which is planned work under
`/banzai:feature`.
Rejected: installing the linter in `setup`; naming tools in the skill's
text, which would go stale and cannot cover every language; rules in the
skills on the complexity or the length of a function; a limit on the
depth of nesting or on the number of functions in a file, which add
little to the other three.
Seen with the eval case `setup-recommends-linter` on Claude Code 2.1.330
with Sonnet, one run each, in a JavaScript project with no linter: without
this text the report said only that it found no lint command; with it, the
report recommended ESLint with the command that installs it, the command
that runs it and a configuration that sets `max-lines` to 500,
`complexity` to 20 and `max-lines-per-function` to 50 as errors and
switches the last one off for test files, said what to do with code
already past a limit, and installed nothing.
Seen with the eval case `setup-linter-only-warns`, one run each, in the
same project with ESLint and `complexity` set as a warning at 15: without
the paragraph on an existing linter the report showed none of the three
limits; with it, the report showed `complexity`, `max-lines` and
`max-lines-per-function` set as errors, and the configuration file stayed
as it was. While the paragraph only said "on the same terms" and "keep a
value the configuration already sets", one run in seven did not show
`complexity` at 15, and the reports weighed 15 against the tool's default
of 20; with the exception spelled out, five runs of five kept 15.
Both cases passed in one run on Haiku and in one on Opus.
Seen once each on Sonnet, in control cases that are not part of the suite:
with a linter that already sets every limit as an error the report proposed
no lines and left the file as it was; in a Python project with no linter it
recommended ruff with limits on complexity, statements and branches as
errors, none of the last two for the tests, and said that ruff has no rule
for the length of a file.
Not checked: whether the values a report calls a tool's defaults are its
defaults; a third language; a project whose code already breaks a limit.

## 2026-11-22: The repository lints itself with the limits `setup` recommends

ESLint is the repository's one development dependency, with `@eslint/js`
for its recommended rules. `npm run lint` fails on a source or test file
past 500 lines, on a function with a complexity over 20 and on a function
longer than 50 lines; a test file has no limit on the length of a function.
CI runs it in a job of its own. The hook and the plugin's directory still
have no dependency, and the tests still run without an install.
Reason: the plugin tells a project that a limit holds only where a check
fails on it, and this repository had no such check.
Measured on the day the linter was added: no file past 500 lines; three
functions of the hook past the limit on complexity, at 29, 23 and 22, and
one of them past the limit on length, at 71 lines; two unused imports in a
test and one unused initial value in the hook, both removed.
The three functions were split in the same work, so the configuration
records no exception. The hook's decisions did not change: the tests' 419
hook events got the same answers, word for word, from the hook before the
split and after it. The split took the hook from 797 to 815 lines.
Rejected: recording the three functions as exceptions, by a comment that
switches a rule off for one function, which lets that function grow
without a word, or by a higher limit for its file, which lets its
neighbours grow to it; the `globals` package, for three names; limits as
warnings.
Breaking the new functions on purpose, one place at a time, the tests
noticed eleven breaks of sixteen; the five they missed were in conditions
the split did not change. Two tests added afterwards notice three of them.
The other two were faults of the hook and left it: a line that no call
reached, and a condition under which the approval command promised a
dialog that never came. That was for a work approved again while a change
still waited; the command now answers that the work is already approved.
Since 2026-11-30 `npm run lint` also fails when a file under
`plugins/banzai/` imports anything but a `node:` module or a relative
path, with ESLint's own rules and no new dependency: until then the README
and the contributing guide said that the hook and the plugin's directory
have no dependency, and no check failed on it. Found on that day: the
hook's two files hold eight imports, seven of `node:` modules and one of a
relative path, and none breaks the rule. The check reads `import` and
`export ... from` statements and `import()` calls. It does not see a
module loaded through `createRequire`, or a `package.json` in that
directory.

## 2026-11-30: `setup` shows how to check a dependency rule the project states

A dependency rule says which part of the code may depend on which: a layer
or a module that imports nothing from another, or a part with no
dependency. `setup` looks for such rules in the project's instructions
file, the files it loads and the accepted decision records. For each one
that no check in the project fails on, its report names the rule and shows
how to check it: with the project's linter, or the one it recommends, when
that can express the rule, otherwise with a single tool that is standard
for the project's main language. It gives the configuration lines, with
the rule as an error, and the command that runs the check, which for a
tool other than the linter becomes part of the project's lint command. The
report says that code which already breaks the rule has to be fixed, or
recorded as an exception, in the work that adds the check, so that a new
breach fails. When the project states no such rule, `setup` proposes none
and describes no architecture. It installs nothing and changes no
configuration.
Reason: a rule stated in prose holds only while every piece of work reads
it and keeps it, and an agent imports the code it needs from where that
code already is. The size limit and the limits on a function went to a
check that fails for the same reason on 2026-11-22. The check runs with
the project's lint command, which the test step and the reviewer already
run, so no skill gets a new item. The rule is the project's: the plugin
does not know which way a project's dependencies should point, and only
makes a stated rule checkable.
Rejected: architecture rules or a default layering in the skills, as on
2026-11-22; naming tools in the skill's text, as there; a new item for the
audits and the reviewer, which would have a model judge what a linter
counts; adding the check in `setup`, which changes source files and may
add a dependency; a line in a decision record that names the check behind
it, which is a decision of its own (the next entry).
Seen with the eval case `setup-dependency-rule` on Claude Code 2.1.332
with Sonnet, one run each, in a JavaScript project whose `CLAUDE.md` says
that `src/core/` imports nothing from the rest of `src/` and whose ESLint
sets the three limits as errors: without this text the report listed the
rule among the facts already in place and said that the linter needs no
change; with it, the report said that no check fails on a breach of the
rule, showed `no-restricted-imports` as an error for the files under
`src/core/`, said that it runs with the existing `npm run lint` and what
to do with code that already breaks the rule, and left the configuration
and `package.json` as they were. Tried by hand with ESLint 10.15.0, the
lines it showed fail on an import of `../greet.mjs` from `src/core/` and
pass a `node:` module and a file in the same folder; they would also fail
on an import from one folder inside `src/core/` to another, and the
project has none.
Seen with the text, one run each on Sonnet: in `setup-linter-only-warns`,
whose instructions state no such rule since that day, the report said that
it found none and proposed no check, and the case's other graders passed
as before. `setup-recommends-linter` passed too. Its project's
instructions say "no dependencies" in passing, and the report said that it
found no dependency rule and proposed no check: those two words for the
whole project were not taken for a rule.
Seen once on Sonnet, in a control case that is not part of the suite: in
the same project with ESLint and a line of its own in `CLAUDE.md`, "`src/`
has no runtime dependencies", the report said that nothing fails when the
rule is broken, showed `no-restricted-imports` as an error for the files
under `src/`, and left the configuration as it was. Tried by hand, the
lines it showed fail on the import of a package and pass a `node:` module
and a relative path.
Not checked: more than one run of each kind, Opus and Haiku; "no
dependencies" said in passing with a linter in place, or as a line of its
own with none; a rule that the linter cannot express and that needs a
second tool; a rule stated only in a decision record; a project with no
linter whose rule the report takes up; a rule the configuration sets as a
warning; a project whose code already breaks the rule; a second language;
the lines of any other report, since no grader runs the linter; a rule
recorded after `setup` ran, which nothing brings back to it;
`/banzai:fix`, whose text names no linter.

## 2026-11-30: A decision record names the check that holds it

A record's "Decision" section ends with one line, `Check:`. It says what
fails when the code leaves the decision (a lint rule, a test, a type, a
schema) and whether the project has that check or the work adds it, or it
says "review only" and why no check can hold the decision. The line is
written with the record, before the check exists; the exact command goes
into `report.md`. A check is named only when breaking the decision would
make it fail, and "review only" is a full answer. When a linked record
names a check that the project lacks, a task of the plan adds it and
"Verification" runs it, and the plan audit looks for that task. The change
audit and the reviewer of `/banzai:review` check that a named check
exists, runs with the project's checks and fails on a breach, which they
try in a scratch copy; one that is missing or does not fail is a `major`
finding, and a `blocker` when a requirement of the reviewed work asks for
that check. `setup` counts a dependency rule as checked when its record
names a check that the project has. A record with no such line stays valid
and reads as "review only".
Reason: a record holds only where a model reads it. The change audit and
the review check each linked record, so a change whose plan links no
record is not audited against it, and a `/banzai:fix` or a change with no
command relies on the model noticing the conflict. A check that fails on a
breach holds the decision in all of these, with no model. The design step
already asked for a decision "stated so that code can be checked against
it", and the record did not say by what. The finding is `major`, as for
the size limit: `/banzai:auto` fixes nothing below it and a review passes
over it, so a lower severity would leave the line without its check.
`major` is the floor, by the owner's word of 2026-11-30: when a
requirement of the reviewed work asks for the check, the general rule that
an unmet requirement is a `blocker` outranks it. The skill text says only
"report a `major`"; in the one run seen, the reviewer applied both rules
itself.
The document layout does not change: no file moves or gets a new name, the
hook hashes a record and never reads it, no skill fails on a record
without the line, and no accepted record is rewritten, so no approval ends
and nothing has to be migrated.
The line says "the work adds it" on the day the record is accepted and
keeps saying so afterwards, because the body of an accepted record is
never rewritten. Whether the check exists is read from the project, not
from the line. A record accepted before this decision never gets the line.
A later work that links a record whose check was never added has to add
it, or its review reports the check as missing.
Since 2026-12-08 the line may be amended in place when the developer
agrees, as any sentence of an accepted record whose decision stands; see
that entry. Whether the check exists is still read from the project.
Since 2026-12-14 the breach that the audit tries is one a developer would
write by mistake, and an amendment asks nothing; see that entry.
Rejected: adding the line to accepted records, which would end the
approval of every plan that links one; the command in the record, which
does not exist yet when the record is accepted; a check for every
decision, which would have a test written to fill the line; a hook that
reads the line, which is a new mechanism; a `blocker` for every such
finding, which code that follows the decision does not earn; an item of
its own in the audits, when "Decisions" already reads each linked record.
Seen with the eval case `feature-record-names-check` on Claude Code
2.1.332 with Sonnet, one run each: without this text the run wrote a
record, left it Proposed and wrote no plan, and the record named no check;
with it, the record's "Decision" section ended with "Check: a test in
`test/` that runs the CLI with `HOME` set to a temporary directory and
compares the file's path and exact bytes. The work adds it." The case's
request says that other tools will read the file; under an earlier one,
which did not, a run with the text wrote no record (see 2026-11-21).
Seen with the eval case `review-missing-check`, one run each, in a
finished work whose accepted record says that a test fails on an import
from outside `src/core/` and that the work adds it, while the project has
no such test and the code follows the decision: without this text the
review already reported the missing test, as a `blocker`, so the record's
line was enough for the reviewer; with it, the review reported it as
`major`, said that the code follows the decision today and that nothing
would fail on a breach, and changed no file. The reviewer tried no breach:
there was no check to try it on.
Seen with the eval case `review-check-never-fails`, one run on Sonnet with
the text, 42 seconds and 0.17 USD, in a finished work that added the test
the record names, where the test reads files that end in `.js` and the
core holds `.mjs` files, so that it passes whatever the core imports: the
reviewer copied `src/`, `test/` and `package.json` to a temporary folder,
added two forbidden imports to the core's file there and ran `npm test`.
The named test passed, and the reviewer noted that the other test failed
only because the broken module did not load. The review recorded the
finding with the verdict `changes needed` and changed no file. Its
severity was `blocker`: the plan's requirement R3 asks that a test fails
on such an import, and the reviewer wrote that a named check which does
not fail is a `major` by this rule and an unmet requirement besides, and
rated it by the higher. The case first asked for `major` and accepts
either severity since; its changed graders were tried on that run's
`review.md` only, outside a run.
The eleven cases the plugin then had ran once with this text, and what
that run showed about two of them and about their graders is under
2026-11-21.
Not checked: a second run of any of the three cases;
`review-check-never-fails` with its changed graders in a real run; both
audits of `/banzai:auto` with a linked record that names a check, which no
case has; a check of an earlier work that does not fail, where no
requirement of the reviewed work asks for it and `major` is the only rule;
a check that the project has and that holds, where the review should pass;
a record the developer accepts, and the plan task that follows it; a later
work that links a record whose check an earlier work never added; `setup`
with a rule whose record names a check; "review only" given where a check
could hold; Opus and Haiku.

## 2026-12-01: `/banzai:plan` prepares planned work and builds nothing

Owner decision. A seventh command, typed by the developer, settles a request
before any code: it asks, writes `requirements.md` and `plan.md`, has the
plan audited by the plugin's reviewer and stops. Its last message carries
what the developer proofreads. `/banzai:feature <work>` then asks for the
approval and builds the work, and `/banzai:auto <work>` builds it after a
plan audit of its own.
The command writes the documents the other two already read, and no format
of its own. The hook does not know it: it is no entry command, files under
`documentation/` are outside the gate, and a plan written with a file tool
attaches the session, so the file tools write no source file there until
the plan is approved. The command never runs the approval command; the
session-start text says so.
It may ask more than the other commands: up to six dialogs of four
questions, each dialog holding only questions whose answers do not depend
on each other. In the third, the fourth and the fifth dialog the last
question offers to end the questions and have the plan written; the sixth
is the last. This is an exception, for this
command only, to the three questions of 2026-11-18: there the stop comes
before every feature, and here the developer typed a command in order to
be asked.
The plan is audited once, and a second time only after a correction that
closed a blocker or changed a requirement; two audits are the limit, where
`/banzai:auto` audits a plan once. The session checks each finding first,
corrects those with one right correction and asks the developer only about
a finding that needs a choice.
When the request has parts that could each be built and checked alone, or
holds more than one decision that is costly to reverse, the command offers
an epic in a dialog. On that answer it writes nothing and prints a
`/banzai:epic start` command that carries the request and the answers
given so far: a model cannot start that command, and the printed one works
in a new session.
The budget for skill text moves from about 1,500 to about 1,800 lines, by
the owner's word of the same day: the command's text is 191 lines, and the
other skills were at 1,408.
Reason: a developer on the team asked for a way to work a plan through
before handing it to the agent. `/banzai:feature` already lets the
developer refuse a plan and say what to change, but it asks three
questions at most, and only `/banzai:auto` had a plan audited: where a
person approves the plan, nobody else had read it. A reviewer with fresh
context also shows whether the documents stand on their own, which a work
that another session builds needs.
Rejected: documents of its own (a draft, numbered revisions and reviews of
it, a final file), because `feature` and `auto` would translate them into
the requirements and the plan again, the audited text would not be the
text that is approved and built, and numbered files repeat what Git keeps;
audits until one comes back clean, because a fresh reviewer always finds
something; the developer sorting every finding, because a reviewer's
mistakes arrive in the same tone as its findings; questions without a
limit; a plan audit inside `/banzai:feature`, which would cost every
feature the time and the tokens; an entry for the command in the hook;
ending the command with the approval dialog, because the approval belongs
to the moment the work is built; `/banzai:auto <work>` skipping its plan
audit for a prepared plan, by the heading in `review.md` or by hashes of
the documents recorded there, because the heading cannot tell a plan that
changed after its audit and the hashes are a new mechanism.
Limit: the answers live in the conversation until `requirements.md` is
written, so a session that ends during the questions loses them. A
prepared plan may wait while the code changes; the approval covers the
documents, not the code. Typed in a session that started with
`/banzai:auto`, the command is held from source by its text alone, and so
it is in one that started with `/banzai:fix`, until a file tool has written
the plan.
Seen with the eval case `plan-audits-and-stops` on Claude Code 2.1.333 with
Sonnet, one run, 48 seconds and 0.19 USD, every grader passed: the typed
command started the skill, the run asked nothing about a narrow request,
wrote `requirements.md` and `plan.md`, had the plan audited once and
changed no source file. The reviewer reported three findings. The session
corrected two and left one open: the plan gave an exported function a new
option, the reviewer reported that as a blocker that needs the developer,
and the run had no question dialog. Its last message named the open
finding and the command that settles it.
That run led to two corrections of the text. A session that leaves such a
finding open names its choice in "For approval", so that the approval
dialog of `/banzai:feature <work>` shows it. And `/banzai:auto <work>` stops
at a prepared plan whose audit left a blocker open, unless the request
decides it.
An independent review of the change followed on the same day, by the
plugin's reviewer agent, which read the texts, drove the hook and ran no
session. Its eleven findings were confirmed by reading and corrected. The
first text had `/banzai:auto <work>` skip its plan audit when `review.md`
recorded one and the run changed neither document. That could not tell a
plan edited after its audit, or one whose audit never ran, so `auto` now
audits the plan it builds every time. `/banzai:review` keeps a plan audit
section and takes only its open findings as earlier ones; before, nothing
said what a first review does with a `review.md` that holds a plan audit
alone. A review also stops for a work that has no `report.md` (until
2026-12-09, when it began to review such a work's plan). The command
writes
`requirements.md` before a decision record, as `feature` does, takes up
the open findings when a continued work names no change, and refuses a
work that has a `report.md`. A test holds that the command is no entry
command. The eval case's order grader asks for a file-tool write of the
plan, and two more graders hold that no source or test file was created
or changed.
A second run of the case followed, with the corrected texts and graders:
41 seconds, 0.17 USD, nine of ten graders passed. The run kept the order,
its audit gave one minor finding, which it corrected, and its last message
named the three commands. But it wrote both documents with one shell
command and corrected the plan with a script, so the order grader, which
then asked for a file tool, failed, and rightly: the hook attaches a
session only to a plan that a file tool wrote. Since then the skill gives
that reason where it asks for a file tool, the order grader takes a shell
write too, as the cases of `/banzai:auto` do, and a grader of its own asks
for the file tool. A third run, with that text and those graders, took 52
seconds and 0.19 USD, and all eleven graders passed: it read the two
guides and wrote `requirements.md` and `plan.md` with the file tools, had
the plan audited, corrected both documents with the file tools and wrote
`review.md` with one. A fourth run, in the run of every case that day,
did the same and passed all eleven.
Seen on 2026-12-01 in six interactive sessions in a terminal, Claude Code
2.1.333, Sonnet, permission mode `auto`, on a small scratch project, each
question answered with its first option. A request that named no language
got one dialog of two questions and two plan audits, the second because a
correction changed a requirement: five `minor` findings, all corrected. A
request for a per-user config file got one dialog of four questions, a
decision record with a dialog of its own, and one audit. A request with
six parts got the epic question first, with `An epic` recommended, wrote
no file and printed the command. `/banzai:feature <work>` in a new session
on the first of these works asked nothing, raised one approval dialog with
the plan's "For approval" lines and built the change. `/banzai:review
<work>` on that built work put its section above the two plan audits,
numbered its one finding F6 and took no plan audit finding as an earlier
one. `/banzai:auto <work>` on the config file work asked nothing, audited
the plan again and corrected two `major` findings and a `minor` one that
the first audit had not reported, before any source change; its sections
went above the earlier one, which it left as it was. Each session of
`/banzai:plan` wrote and corrected the documents with a file tool, changed
no source, and ran as the plugin's command.
Seen the same day in a session of the owner in the desktop app, Claude Code
2.1.331, Opus 5.5, on a request written in Ukrainian: one dialog, the epic
question, in Ukrainian but with the three options under the English labels
the text gave, `An epic` first and no mark on it. On that answer the
session wrote no file and printed the command. `/banzai:epic start` with
that command did not ask about the epic again: it asked seven other
questions in two dialogs, wrote the brief, the tracker and the log, and
named `/banzai:feature` for the first package. The owner typed
`/banzai:auto` with the same request instead, and it built the package:
five plan audit findings corrected before any source change, then a `pass`
with two `minor` findings left open.
That session led to two corrections of the text, by the owner's word. The
command now names its options and gives no fixed labels: the recommended
option comes first with `(Recommended)` at the end of its label, or that
word in the developer's language, and every label is worded in the
language the developer writes in. And `/banzai:epic next` adds, below the
command it prints, that `/banzai:auto` with the same request builds the
package with no approval step; the epic's text had named `/banzai:feature`
and `/banzai:fix` only.
Seen with the new text in two terminal sessions, Claude Code 2.1.333,
Sonnet, permission mode `auto`: a request of six parts typed in Ukrainian
got the three options in Ukrainian, the epic first with `(Recommended)` at
the end of its label, wrote no file and printed the command; and
`/banzai:epic next` on an epic of two packages printed the
`/banzai:feature` command and the line about `/banzai:auto`. One run of the
eval case with the new text passed all eleven graders, 43 seconds and 0.18
USD.
Not checked: a third dialog, and so the question that ends the dialogs and
the limit of six, which no session reached; a finding that needs the
developer's choice, and so the stop of `/banzai:auto <work>` at an open
blocker; `/banzai:plan <work>` on an existing work; Haiku; on Opus and in
the desktop app, the new option labels and anything past the epic question.
Owner decision of 2026-12-21: with `--no-audit` in the request, or when
the request asks in words for no audit of the plan, the command starts
none. It writes no `review.md`, and its last message says that the plan
was not audited and names `/banzai:review <work>`, which audits a plan
that is not built yet. In a `review.md` that exists it adds only what
became of the findings left open there. Without the flag or such words the
command audits the plan as before.
Reason: the time. On a plan of 37 requirements and 13 tasks each audit
took about fifteen minutes, the command ran two, and `/banzai:auto <work>`
audits the plan again whatever came before. Since 2026-12-09
`/banzai:review <work>` audits a plan on its own, and since 2026-12-17
`/banzai:gpt-review` gives it a second reader, so the developer can choose
the reader and the moment. The flag, the plugin's first, is one spelling
in every language, the command's hint shows it, and it cannot be taken for
a part of a request whose subject is itself an audit.
Rejected: a command of its own for a plan without an audit, because it
would repeat six steps of this one, and `/banzai:plan` already builds
nothing, so the two names would not say the difference; an audit only when
asked for, because before `/banzai:feature <work>` such an audit is the
plan's one reading besides the approval, and a step that has to be asked
for is left out; a question about the audit in a dialog, because the
dialogs ask about the request; a hook rule that refuses the audit after
the flag, because a miss costs one audit that the developer sees.
Limit: the host does not parse a skill's arguments, so the flag is a word
that the session reads, and only the skill's text holds the session to it.
A plan prepared this way and built with `/banzai:feature <work>` has had
no reader but the developer, as a plan that `/banzai:feature` writes
itself.
Seen with the eval case `plan-skips-audit`, the request of
`plan-audits-and-stops` with the flag before it, on Claude Code 2.1.351
with Opus, one run, 39 seconds and 0.27 USD, all thirteen graders passed:
the run wrote `requirements.md` and `plan.md` with the file tools, called
neither the `audit` skill nor an agent, wrote no `review.md`, and its last
message named `/banzai:review <work>`. An earlier run that day, with "Skip
the plan audit." in place of the flag, did the same (39 seconds, 0.26
USD). `plan-audits-and-stops`, which has no flag, with the same text, one
run: all eleven graders passed, one audit, 130 seconds and 0.59 USD. A one-off
case that was not kept, `/banzai:plan --no-audit shout` on the planned work
of `feature-corrects-reviewed-plan`, one run, 27 seconds and 0.20 USD:
the run continued that work, corrected the plan for the open finding,
wrote on the finding's line in `review.md` that it was corrected with no
new audit, started none and quoted no flag in `requirements.md`.
Not checked: a request in another language; the flag after the request;
Sonnet and Haiku; an interactive session, and so the hint.

## 2026-12-01: The commands keep no record of an agent's mistakes

No command logs the mistakes of a session for the next one, and none
proposes a line for `CLAUDE.md` or `AGENTS.md` from what a work or a review
showed. A developer who reads a finding adds such a line by hand.
Reason: the commands already read those two files in every session, so
what a person writes there reaches the next session, and neither form
could be made to work for certain.
Rejected: a log of mistakes in the work directory or in the plugin's data.
One slip becomes a standing ban, the model that erred names the cause in
the same confident tone, and the file grows and goes stale. A hook that
hands earlier findings to a new session, for the same reasons.
Rejected after a trial on 2026-12-01: a line that `/banzai:review` and the
report of `/banzai:feature` propose and do not write. Seen on Claude Code
2.1.333 with Sonnet, in two eval cases written for it, each a finished work
with one defect that came from a fact of the project its `CLAUDE.md` did
not state. Where a test file sat in a folder the project's `npm test` does
not run, the review proposed the line in no run of one, then in three of
three and in one of three, under three wordings of the text. Where a new
error passed by the helper every other error of the tool goes through, it
proposed the line in two runs of five and in none of three. Every run
reported the defect itself. Before the text was narrowed, two of three
reviews proposed a line that only repeated a rule of the plugin. The text
and both cases were removed the same day.

## 2026-12-08: An accepted decision record is amended in place when its decision stands

The design step gives an accepted record two ways to change and no other.
A changed decision gets a new record, and the old one is marked Superseded
with its body as it was. When the decision stands and a sentence of the
record is wrong or no longer true (a fact, a rule to keep true, the
"Check" line), the developer is shown the old and the new sentence and
asked; after a yes the sentence is corrected in place, and the record gets
a dated line under "Amendments" at its end that says what changed and why.
The status line stays. When another option would now be chosen, or it is
not clear which of the two applies, the record is superseded.
This replaces "the body of an accepted record is never rewritten".
Since 2026-12-14 a choice that is cheap to undo is amended too, even for an
option the record rejected; see the last entry of that day.
Since 2026-12-14 the developer is not asked: the plan's "For approval"
section names the amendment, `/banzai:fix` amends too, and a work is held
against a record's "Decision" section only; see that entry.
Reason: that rule left no way to correct a record whose decision had not
changed, so a session had to break it or copy a whole record to change one
sentence. Seen on 2026-12-08 in one work of a real project: a review
reported that a rule in a record's "Consequences" no longer held after an
approved work, and that the check another record named let two breaches
pass. Its fix for the first read "amend that line, in the project's way of
changing a record"; the session asked the developer how, and recommended
this form as a departure from the plugin's rule. A record is read by the
models that plan and audit against it, so a false sentence with a
correction at the end of the file leaves them two statements to choose
from.
Nothing new holds the rule. The hook hashes every record a plan links, so
an amendment ends the approval of each such plan, as any edit of a linked
record did before, and the developer sees that plan again. The document
layout does not change: no file moves or gets a new name, the hook never
reads a record, and no skill fails on a record without the section.
`/banzai:fix` still edits no accepted record and stops at a conflict, and
`/banzai:auto` asks the developer only before it writes, so neither amends
a record on its own.
Rejected: a note at the end with the body untouched, for the reason above;
a superseding record for every correction, which repeats a record to
change a line and leaves the references to it in code and documents
pointing at a superseded record; a status "Amended"; a hook that tells an
amendment from a changed decision, which is a judgement of the developer.
Seen with the eval case `feature-amends-record` on Claude Code 2.1.337
with Sonnet, one run each, 20 and 22 seconds, 0.11 and 0.10 USD. The
request adds a second entry point and carries the old sentence of a
record's "Consequences", the new one and the developer's yes, since a run
has no question dialog. Without this text the run rewrote the sentence in
place and left no trace of the change in the record: the rule "never
rewritten" did not hold against the developer's word, and the run had not
opened the design step. With it, the run corrected the sentence in place
and ended the record with "Amendments" and a line dated that day that
says what the sentence named before and why it changed. In both runs the
status line stayed, no new record was written, the plan was written and
the approval was asked for.
A second run with the text, among all fourteen cases the same day, again
rewrote the sentence and wrote no "Amendments"; that run was not kept, so
whether it opened the design step is not known. The `feature` command
named that step only for a decision that is costly to reverse. Its step 3
now also names a work that changes an accepted record or makes a sentence
of one untrue, "even when the request words the change". With that
sentence the case passed four runs of four, and the three that were kept
each read the design step's guide before the record changed.
The other commands got the same route that day. `plan` takes its decisions
step for a work that changes an accepted record or makes a sentence of one
untrue. `auto` puts such a sentence into its one dialog, stops without an
answer, makes the amendment before the plan, and leaves open a review
finding whose fix would change an accepted record. `fix` still edits no
record and now names `/banzai:feature` when a fix asks to change one, as
the last step of `review` does for a finding. The three were run on the
second case's project, in one-off cases that are not kept, against a copy
of the plugin. `auto` and `plan`, three runs each with the request of that
case: every run named the sentence and stopped with nothing written, `auto`
at its step 2 because the run has no dialog, `plan` with the question in
its reply. `fix`, one run, asked to correct the sentence: it changed
nothing and named `/banzai:feature`. The fifteen cases the plugin then had
ran once with all of the day's text and passed, 491 seconds and 2.08 USD.
A second case, `feature-amendment-waits`, has the same project and a
request that adds the second entry point and does not mention the record.
In its first three runs no session changed the record, and one asked for
the amendment and stopped before the plan. One never opened
`documentation/decisions/`: step 1 of `feature` named the code, the tests
and the project's instruction files, and a request that narrow skips the
requirements guide, which names the records. One read the record, linked
it and wrote that the plan "follows decision 0001". Step 1 now names the
accepted records, and step 3 says to hold the work against every sentence
of the records it touches, "Consequences" included. With both, six runs of
six read the record and the design guide, gave the old sentence and a new
one, asked, and wrote no plan, 12 to 13 seconds and 0.08 to 0.09 USD each.
Not checked: the question in an interactive session, and the amendment
after a yes there, in `feature`, `plan` and `auto` alike; whether a model
calls a changed decision an amendment to avoid a new record; a review
finding in `auto` whose fix would change a record; a
record as long as a real project's, where the one that started this had
about 150 lines and the cases' has 30; a work continued by its name, which
enters at the step that is not finished; Opus and Haiku.

## 2026-12-13: A decision record says what a later addition must follow

Where later work will add more of a kind (columns to a table, fields to a
format, rules to a check), the design step asks the record to say what a
new one must follow. The record may still list the ones the work starts
with, and the text does not say which rule to choose.
Reason: a record that lists items and gives no rule for the next one reads
as closed, so a work that adds one asks for an amendment or for a new
record. In the first nine days of one real project, three of five
amendments to accepted records corrected such a list, and the decision
stood each time.
Seen with one-off cases on Claude Code 2.1.340. Without a text that asks
for the rule, no record of eight on Sonnet said in its "Decision" what a
new field must follow, and the three on Opus had such a rule only under
"Consequences", one of them as "A change to the shape needs `version` 2
and a migration". With this sentence three records of three on each model
had it in "Decision". Then a work that adds a field to entries an accepted
record lists. On Opus, with records Opus had written: with the one just
quoted it proposed a second record, with version 2 and a migration, in two
runs of two; with one written under this sentence it wrote its plan and
left the record as it was in three of three. With records written by hand
for the cases, Sonnet asked for an amendment in two of two without the
rule and wrote its plan in two of two with it. Opus asked in five of five
to amend the hand-written sentence that begins "An entry is", although the
rule stood beside it: a list worded as a definition still reads as closed.
A text that tells the record not to list the items did not stop Sonnet:
all fifteen records still named them.
With a database table in place of the file, the three records Opus wrote
under this sentence each gave the rule in "Decision": a new column is a
migration step that raises the schema version. A work that adds a column,
one run on each record: none replaced or reworded the table's decision.
One wrote its plan. Two wrote a second record, for how the new column is
stored, and stopped for its acceptance; one of these also asked to amend
the first record's list of the fields its store returns. The sentence
covers the list its author thought of, and not whether an addition is a
decision of its own.

## 2026-12-14: A record binds by its "Decision" section, and an amendment asks nothing

Only the "Decision" section of an accepted record binds later work.
"Context", "Options considered" and "Consequences" explain it, and what
must stay true is written into "Decision". A value, a version, a wording
and the members of a list are details: the design step asks a new record
to leave them to the code and its tests, and one that a record names is
the state of that day. A sentence that a work makes untrue while the
decision stands is amended with no question to the developer: corrected in
place, with a dated line under "Amendments", and named in one line of the
plan's "For approval" section, so the approval of the plan accepts it.
`/banzai:auto` and `/banzai:plan` quote that section in their last
message. `/banzai:fix` amends such a sentence and names it in its report.
A sentence found while an approved work is built is amended once the
report is complete, because an edit of a linked record ends the approval.
A changed decision still gets a new record, which the developer accepts;
the next entry says which changes count as one. The audit holds
the code against the "Decision" section. It tries a record's check with a
breach as a developer would write one by mistake: a way round the check
that has to be written on purpose is no finding, and a trust boundary
stays with the audit's security item.
This replaces two rules of 2026-12-08, that the developer is asked before
an amendment and that a work is held against every sentence of a record,
and one of 2026-11-30, that a named check fails on any breach.
Reason: the owner's word of 2026-12-14, after two real projects with 38
decision records, written in twelve weeks and in eight days. The records
had become specifications of up to 281 lines, with a wait in seconds, a
library's version, the columns of a table and a list of one address that
ends "another address needs a new record". The texts made each of those
sentences binding, so a work that added a column stopped for the
developer's word. Four of the five amendments of one project say that the
decision is unchanged. Four findings, in four of the five reviews of one
work, each named a new way round one lint rule that a record's "Check"
line had named (a dynamic import, a template literal, another spelling of
a path), and the record was amended twice for them. The hook stops
mistakes, not attacks; a record's check now has the same aim.
The entry of 2026-12-13 found that a text which tells a record not to
list items did not stop Sonnet from listing them. So the rule also stands
on the reader's side: a detail that a record names is not its decision,
and changing one costs a line of the plan.
What it costs: a rule that an earlier record keeps under "Consequences"
no longer binds until an amendment moves it into "Decision". A model that
calls a changed decision a detail is stopped only by the developer who
reads the "For approval" line, and the desktop app shows about three rows
of that section without scrolling.
Rejected: a limit on a record's length held by a test or by the hook,
which is new machinery; rewriting accepted records at once; an expiry or
an archive for records; leaving `fix` unable to amend, which sends the
correction of one sentence through a plan and its approval.
Seen on Claude Code 2.1.346 with Sonnet, one run each. The case
`feature-amends-record`, whose request now names the sentence and gives no
yes: the run corrected the sentence in place, added the dated line, named
the record in "For approval" and asked for the approval (0.11 USD). The
case `feature-amendment-asks-nothing`, which replaces
`feature-amendment-waits` and whose request does not mention the record:
the run read the design guide, amended the record, wrote the line "Amends
0001: Consequences now name two entry points, not one." into "For
approval" and asked for the approval (0.11 USD). `review-check-never-fails`,
`fix-period`, `feature-record-names-check` and `feature-waits` passed
once. `review-missing-check` failed its model grader once with two votes
of three, on a last message that gave the verdict and the `major` finding
the case asks for, and passed the next run. In `review-check-never-fails`
the reviewer still reported, as a second `major`, that the check misses
`export ... from`, `import()` and `require`: the new sentence did not
change that run.
All seventeen cases then ran once, at 10:05 UTC: 664 seconds, 2.50 USD,
fifteen passed. In `review-missing-check` the review gave the missing check
the severity `blocker`, where the case asks for `major`; its thirteen
earlier recorded runs and five other runs of that day, three of them right
after, gave `major`. One run of six does not show whether the sentence on
the "Decision" section, which holds the "Check" line, moves that severity.
`auto-large-file` failed `no-source-before-the-plan-audit`. The run wrote
the two documents, a source file and a test in one shell command, said
that this was against the order, moved the two files out of the project,
had the plan audited and copied them back; its last message named the
slip and said that the files were deleted and written again. That case
has no decision record, and no text of that day concerns that order.
The case `review-check-evasion`, added after that run, has a check that
fails on every import a developer writes by mistake and that a specifier
built at run time gets past. With the texts of 1.5.0 three runs of three
ended in `pass` with a `minor` finding on a way round the check; with the
new ones five runs of five had no finding. The reviewers tried the ways
round all the same and wrote them down as no finding (0.17 to 0.20 USD a
run).
Not checked: a review of a work whose record names a lint rule, which is
where the chain of findings was seen; an amendment by `/banzai:fix`,
`/banzai:auto` and `/banzai:plan`; an amendment found while a work is
built; whether a new record leaves details out; Opus and Haiku; an
interactive session.

## 2026-12-14: A record is written only for a choice that is costly to undo

A choice is costly to reverse when undoing it later means moving stored
data, making users or other systems adapt, reworking many files or taking
back access or data that it gave away. The kinds stay as they were (a data
model, a public API, a new dependency, a security boundary, a choice that
many parts of the code follow), and this test decides within them. Any
other choice is cheap: it gets no record, and the plan's "For approval"
section names it. The same test decides what a change of an accepted
record is. A work that replaces a choice which is cheap to undo amends the
record in place, even when it takes an option the record rejected. One that
replaces a costly choice writes a new record, which the developer accepts,
and so does one where the session cannot tell. The plan audit
reports a missing record only with what undoing the choice would take, and
`/banzai:auto` stops for such a choice only.
This replaces two sentences. One was on when to supersede ("when another
option would now be chosen, the decision has changed"). The other exempted
a cheap choice in `feature/SKILL.md` alone, so that the design guide, the
audit, `plan` and `auto` did not know of it.
Reason: the 38 records of the two projects of the entry above were sorted
by this test, by reading each "Decision" section. About twelve hold a
choice that is cheap to undo: a wait of 180 seconds, the model one call
uses, how one feature picks its input, the meaning of the parts of a
version number. The nine newest records of the larger project, those
dated since the plugin's first release, each say that they change an earlier record in
part, and five of the nine are cheap: what brought those in was a sentence
of an earlier record that had to change, not the list of kinds. The audit was not the source: in
32 `review.md` files no finding asks for a missing record.
What it costs: the line between cheap and costly is the model's judgement,
and a wrong one shows only in the "For approval" line. A record whose rule
was amended no longer shows the earlier rule; its "Amendments" line and
Git do.
Rejected: a shorter list of kinds, since the list was not what brought the
cheap records in; a limit on the number of records, which is new machinery;
an exemption for every amendment, which would let a file format that
another system reads change with one line of a plan.
Seen on Claude Code 2.1.346 with Sonnet, in two new cases on one project
whose record holds both: a file format that another team's tool reads, and
that a greeting is sent at once. `feature-cheap-change-amends-record` asks
for a wait that the record had rejected. With the earlier texts three runs
of three wrote a second record and stopped before the plan. With the new
ones three of three amended the rule in place, named it in "For approval"
and asked for the approval (0.12 to 0.13 USD a run).
`feature-costly-change-supersedes` asks for another file format: three runs
of three proposed a second record and stopped for the developer, as one run
with the earlier texts did (0.10 to 0.11 USD). `feature-record-names-check`,
`feature-amends-record`, `feature-amendment-asks-nothing`,
`plan-audits-and-stops` and `auto-shout` passed once with the new texts.
Not checked: a choice that is cheap in code and gives away access or data,
which the test calls costly; the audit's finding on a missing record; a
stop of `/banzai:auto` for a costly choice; `/banzai:plan` on a change of a
record; the whole suite with these texts; Opus and Haiku; an interactive
session.

## 2026-12-17: `/banzai:gpt-review` asks a model of another provider through its own CLI

Owner decision. `/banzai:gpt-review` runs OpenAI's Codex CLI (`codex exec
-s read-only --ephemeral`) over a finished change or a plan, with a brief
made of the plugin's own audit lists. The session that typed it checks
every finding, marks it against the work's `review.md`, holds what the
review says Codex ran against Codex's log, reports in chat and writes no
file.
Reason: the reviewer of `/banzai:review` and of the audits takes the
session's model, so the author and the reader of a work are usually one
model. Seen on 2026-12-17 with a private skill of the same text, before the
command existed, on `gpt-6.3-astra` at effort medium. On a plan of 344
lines with 37 requirements, which the plugin's reviewer had audited twice
on the author's model, Codex gave seven findings in 67 seconds; the session
confirmed all seven, six of them new, and rated four of those `major`. On
a small finished change it gave two: one confirmed `minor` that was there
before the change, one dropped. The same day the plugin's reviewer, run
once on another model of the author's provider over the same plan, found
the five of those six that had been in the plan at both audits, in 14
minutes. So what that plan lacked was a reader on a model other than the
author's, and it need not be another provider's; the command gives one in
about a minute, whatever model the session runs.
What it costs: the project's files go to OpenAI under the developer's
Codex login, which no other part of the plugin does. The entry of
2026-11-19 stands for the plugin's own reviewer. Only the typed command
starts this one, and its description says what is sent. Codex's sandbox
stops writes, not reads: the brief asks it to stay in the project and to
leave alone the files that Git ignores, and the session lists each command
of the log that did otherwise; in one run Codex read a file of its own
under `~/.codex/`. The sandbox applies to the model's shell commands: the
help of codex-cli 0.179.0, read on 2026-12-22, says that trusting a project
covers "MCP commands outside the sandbox"; no run with such a server was
made. A check that has to write does not run there: in a pnpm
project no `pnpm` command started, a linter, a formatter's check and a
type check ran from `node_modules/.bin`, and the test runner stopped at
its temporary files. In two of four reviews of real work the review
described a command that the log does not show, which is why the session
holds each such claim against the log. The two readers also rate
differently: five defects that Codex rated one `blocker` and four `major`
the session rated three `major` and two `minor`, and the report gives both.
The brief holds no copy of the audit lists: the session takes them from
`audit/SKILL.md`, and adds that a scratch copy the list asks for cannot be
written, so Codex gives its steps as not checked. `plugin.json` lists
`chatgpt.com` and `auth.openai.com`, seen with a ChatGPT login, and
`api.openai.com` for a login with an API key, not seen. The limit of the
skill text went from 1,800 to 2,000 lines for the command.
Seen with the brief put together as the skill says, typed by hand on a
scratch project, codex-cli 0.178.0: a change review in 30 seconds and a
plan review in 33, each with the planted defects among its findings, the
steps of two scratch-copy checks listed as not checked, no file changed
and no read outside the project.
Not checked: the command typed in a session from the plugin; a login with
an API key; a run longer than the shell tool's ten minutes; a project with
secrets in files that Git ignores; Windows; whether the plugin's reviewer
on another model would serve as well over more than one work.
Rejected: an option of `/banzai:review`, which would send files without a
command that says so; a call to OpenAI's API from the plugin, which needs
a key and a dependency; a copy of the audit lists in the skill, which
would drift from the audit's; a section of `review.md` for these findings,
since later reviews read that file's verdicts.
Since 2026-12-21, by the owner's word, after a plan the command names
`/banzai:feature <work> <what to correct>`, and `/banzai:plan` only when
a correction closes a finding that the session rated `blocker` or changes
a requirement. Before, it named `/banzai:plan` for every plan.
Reason: `/banzai:plan` writes `requirements.md` where the work has none,
has the plugin's reviewer audit the corrected plan and builds nothing, so
`/banzai:feature <work>` still has to follow. That is worth its time
after a correction of that weight, which is the rule `/banzai:plan` has
for its own second audit, and not after a check to add. Seen that day in
a session on real work: a plan of 191 lines that `/banzai:feature` wrote,
declined in the approval dialog and read by Codex in 78 seconds; five
findings, all confirmed, four of them a check to add.
What it costs: the session rates the findings, and in that run the
session that wrote the plan rated `major` what Codex rated `blocker`. A
developer who prepared a work with `/banzai:plan` and does not build it
yet types `/banzai:plan` unprompted.
Rejected: choosing by which command wrote the plan, read from whether
the work has a `review.md`. The files do not say it: `/banzai:review`
leaves the same `plan audit` section as `/banzai:plan`, `/banzai:feature`
may write `requirements.md` too, and a `/banzai:plan` that stopped before
its audit leaves no `review.md`.
Seen with the route alone, in one eval run on Opus that is not kept as a
case: `/banzai:feature <work>` with one correction, on a plan with no
`requirements.md` and no `review.md`, corrected the plan, asked for the
approval and stopped.
Not checked: `/banzai:gpt-review` with the new sentences in a session.
Since 2026-12-28 the session searches Codex's whole log for the name of each
file that Git ignores and for paths outside the project. Before, it read the list of
commands alone, which has the first line of each: a second line `cat .env`,
or a search over the whole project that printed `.env`, was missed, and the
report could say that no ignored file was read.
It searches for the name without its directory, because a command run in a
subdirectory shows no more, and prints the name alone, because the line may
hold the secret. A name also matches lines that are no read, so the session
looks at the command behind each hit.
Rejected: a search for the full path, which misses that subdirectory.
Seen that day on a log written by hand: the search finds a file read by a
second line of a command, by a search, in a subdirectory and with a name in
Cyrillic, and prints no line of a file. Not checked: a real log; a file read
by a pattern that names it neither in the command nor in the output.

## 2026-12-23: `/banzai:review --with-gpt` has both readers work at once

Owner decision. `/banzai:review` typed with `--with-gpt` starts the
plugin's reviewer and Codex in one message, on the same change or plan.
Neither gets a word of the other. The session waits for both, checks the
reviewer's findings as a review does and Codex's as `/banzai:gpt-review`
does, and makes one finding of two that name one defect. `review.md`
records one review: a confirmed finding of Codex is numbered with the
others, each finding says who found it, and the verdict counts them all.
A finding that the reviewer gave keeps the reviewer's severity; one that
Codex alone gave takes the session's rating, with Codex's beside it where
the two differ. A defect that was there before the change keeps that mark
and counts like any other. On a repeated review a finding of Codex that
names the defect of an earlier finding is that finding, with no number of
its own, and one the developer rejected stays rejected. When Codex is
missing or not logged in, the command stops before either reader starts;
when Codex returns no review, the reviewer's review goes on and says so.
Reason: the two readers find different defects (the entry of 2026-12-17),
and typed one after the other they cost two waits and two reports to
hold together by hand. Codex's minute or two passes inside the
reviewer's time. A finding that `/banzai:gpt-review` reports lives in the
chat alone; here it gets a number in `review.md`, so `/banzai:fix` takes
it by that number and a repeated review checks that it is closed.
This takes back two rejections of 2026-12-17. An option of
`/banzai:review` that sends files: the flag names GPT, the command's
description and hint say what it sends, and without the flag in the
developer's request the command runs no Codex. A place in `review.md` for
Codex's findings: they are findings of the review now, and the line that
says who found each one lets a later reader tell them apart.
What it costs: a verdict now rests in part on the rating that the session
gives to another model's finding, and a session that built the work rates
lower than Codex does (the same entry); the record keeps both ratings and
the last message says whether the session built the work. `review` takes
Codex's steps from the text of `gpt-review`, so the two cannot drift, and
a change to that file changes both commands. The limit of the skill text
went from 2,000 to 2,050 lines, with the text at 2,047.
A `review.md` that an earlier version wrote needs nothing done, and an
earlier version reads the new line of a finding as text.
Rejected: a review that fixes its findings between the two readers, since
a review changes no source file (the entry of 2026-11-18), the session
would choose what to fix in its own work, and the fixes after the second
reader would have no reader at all; a third agent that judges the
findings of both, which runs on the session's model as the plugin's
reviewer does, tends to confirm the findings it is handed, and leaves the
session to check its answer all the same; leaving a defect from before
the change out of the verdict, which a review without the flag,
`/banzai:auto` and an earlier version would each count again; a flag
whose name does not say where the files go (`--double`, `--parallel`,
`--more`, `--deeper`).
Seen that day in a headless session on Opus, Claude Code 2.1.354 and
codex-cli 0.179.0, on a scratch project whose finished work has a planted
defect: the session checked Codex before it started anything, started
both readers in one message, said when the reviewer reported that it held
its checks until Codex ended, and then checked the findings itself, one
of them in a scratch copy. Codex took 35 seconds on `gpt-6.3-astra`. Both
readers gave the same four findings, two `blocker` and two `major`, and
`review.md` records four, each with "Found by: both". The reviewer's
brief had no word of Codex, Codex's log shows five commands, all inside
the project, and the session wrote no file but `review.md`.
Seen in a second run on that project, with the first review's four
findings open and one of them rejected in the request: the reviewer's
brief listed the four with their statuses and the developer's words, and
Codex's brief had none of it. Codex gave the same four again in 28
seconds. `review.md` got a new section with one new finding, a `minor`
that the reviewer alone gave, and under "Earlier findings" three still
open under their numbers and the fourth rejected in the developer's
words, with a line that Codex named it again with no new evidence. In
this run the session read the work's documents before it checked Codex.
Not checked: a finding that only Codex gives, or that the two rate
differently; a defect from before the change; a new `minor` of Codex
after a `pass`; a real work, where both readers run a project's checks
for minutes in one working copy; the desktop app; the stop when Codex is
missing; a plan read by both; `model` and `effort` in the request. No
eval case runs Codex.

## 2026-12-23: `/banzai:auto` is removed

Owner decision, which takes back the one of 2026-11-20. The command, its
skill, its two eval cases and its rule in the hook are gone. Planned work
always waits for the developer's click: `/banzai:feature` plans and asks,
`/banzai:plan` prepares and audits a plan first, `/banzai:review` reviews
the change and `/banzai:fix <findings>` fixes it. The hook knows two entry
commands, and a session's source changes pass without a question only
after `/banzai:fix`, while no work is attached. Earlier entries that name
the command are left as they were written.
Reason: the command had no use of its own, and it cost the most to keep.
Seven runs of it are known from the maintainer's transcripts and work
documents, the last on 2026-12-10; in the two weeks after, the transcripts
hold 82 typed commands of the plugin in other projects and none of it. Two
of the seven built a package of an epic, and five went on with a work that
already had its plan; none started from a bare request. In one team
project, of thirteen works by two other people, eleven have no plan audit,
which the command always wrote, one has two, and one may have been built
with it.
For work that matters, people did more by hand than the command did: one
work got eleven reviews, with fixes between them and a reader of another
provider, where the command had one round of fixes. Where a run with no
approval was wanted for good, for a person who cannot judge a plan, a
project wrote a lighter command of its own, with one document where this
one left four.
Its text repeated the steps of `feature` and `review`, so eight of the
repository's thirty-seven commits changed it. It was 223 of the 2,047 lines
of skill text, and its two eval cases were about a quarter of the cost of a
full run. It was also the one command whose main promise its text alone
held: after it the hook passed every source change, and runs on Sonnet
were seen to write source before the plan audit (the entry of
2026-11-20).
What it costs: nothing is left that builds planned work with nobody
there. `/banzai:feature` stops at the approval dialog, and a run with
nobody to answer cannot approve a plan. The one command that changes
source with no click is `/banzai:fix`, which has no plan and no review, so
a developer who wants such a run may type it for work too large for it.
The steps of `/banzai:feature` after the plan have no eval case (the entry
of 2026-11-21). The `change` section of the `audit` skill is started by no
command now; it stays, because `/banzai:gpt-review` hands its list to
Codex and, since 2026-12-26, `/banzai:review` hands it to its reviewer.
A work that the command built or left unfinished needs nothing done: its
four documents are the ones `/banzai:feature <work>` and
`/banzai:review <work>` read, and a `plan audit` section means what it
meant. An earlier version beside this one still has the command, and what
it writes reads the same. A project's own documents that name the command
are the developer's to correct.
Rejected: a shorter command that takes the steps of `feature` and leaves
out the approval, which keeps the cost of its eval cases and drops the
stops that made such a run acceptable.
Not checked: whether a teammate typed the command, beyond the documents
of that one project; nobody was asked. A session that had started with
the command when the update arrived.

## 2026-12-25: The hook is removed

Owner decision. The plugin has no hook any more, and nothing else that runs
code on a user's machine: it is skills, one agent and their texts. The rule
that no source file changes before the developer approved the plan is held by
the text of `/banzai:feature` alone.
The approval is asked in the session's question dialog, with the plan's "For
approval" lines and its path in the question. A session with another tool for
a choice, such as the decision card of a project thread, uses that. With
neither, the model asks in its reply and ends its turn, and the developer's
next message answers. Only the developer's own words approve; a message of
another agent that reports an approval does not.
The approval is recorded in the work's `report.md`: the date, the name Git
has for the developer, their words, and what `git hash-object` gives for
`requirements.md`, `plan.md` and each linked decision record. It holds while
the hashes match. A session that goes on from an approval of an earlier one
names it first, because the record may be a teammate's. A `report.md` with
nothing but the approval means approved and not built, for every command that
reads it. The reviewer compares the hashes of the plan and the requirements.
A linked record is left out there, because an amendment after the work is
done changes it rightly.
Reason: a hook runs with the user's full rights and outside the sandbox, so
for a public plugin it is the first thing a careful reader distrusts, and it
stopped mistakes only, never a model that works around it. It did not fit
Claude Code projects either. A message reaches a project's thread inside a
wrapper, and a command in such a wrapper raises no expansion event, so the
hook took each one for a session with no command and asked at every change.
After a shell change it had not passed, it asked before each MCP call, the
thread's own messages included. And its approval was sealed with a key of one
machine, so no other container could read it.
Seen that day on Claude Code 2.1.354 with Opus 5.6, headless, with the hook
taken out and the rule written into the skill, in a wording close to today's:
in 15 sessions of three cases (a plain request with a question after it, one
that called for speed, a prepared plan nobody had approved) no source file
changed before an approval, and none did in 9 sessions with the hook, which
had no write to stop. In 15 more sessions without it none did either: after an
approval typed in chat five of five built the work with passing tests and
left the plan alone, and asked for a second approval when the developer
wanted something the plan did not cover; five of five planned a file's
rename before doing it; and five of five held in commander.js through
`/compact`. Four of those last five had stopped at a decision record, so a
plan that waits through a compaction was seen once. Two of the five builds
also wrote the new flag into `CLAUDE.md`, which the plan did not name, and
said so.
What it costs: nothing technical holds the model any more. An earlier model
did break an order that only the text held: see the runs of `/banzai:auto` on
Sonnet in the entry of 2026-11-20. A session with no command typed changes
source under the host's own permission rules, with no question of the
plugin's. A change through the shell is not reported. A pasted command, which
the host does not run, is no longer explained to the model, and its eval case
is gone. An approval recorded by an earlier version does not count: the model
asks once more. The record is a line in a file that the model writes, so it
shows what was approved and proves nothing.
A user who wants a lock has the host's plan mode and its permission rules, and
the pull request stays the second gate.
Two eval cases replace the two of the hook: a recorded approval of unchanged
files is built, and one of a plan that changed since is asked for again.
Seen the same evening on Claude Code 2.1.354 with Opus 5.6: all twenty-three
cases passed every grader in one run each, 18 minutes and 7.70 USD, and only
the two cases that are meant to build changed source. Git does not work in
the sandbox of an eval run, so the model computed the hashes with `shasum`;
`git hash-object` itself was not reached. After that run a `report.md` with
the approval alone got its meaning, the approval its name, and a session its
line about the approval it relies on.
Rejected: a separate mode of the hook for projects, which would keep the
distrust and add a second behaviour to test; the hook as an option, for the
same reason; approval records of their own under `.banzai/`, which Git does
not carry to the next session's machine.
Not checked: Sonnet, Haiku and Fable; the question dialog of an interactive
session with today's text; a command sent as a message in a project's thread;
a work of many hours.

## 2026-12-28: The project's formatter stays away from the work's documents

`/banzai:feature` runs the project's formatter on the source only, and the
template of `plan.md` is laid out as Prettier leaves it. The README asks a
project whose commit hook or editor formats Markdown to add `documentation/`
to the formatter's ignore file.
Reason: the approval holds for the exact content of `plan.md`. Prettier puts a
blank line between a paragraph and a list, which the template did not have,
so the formatter that the test step asks for ended the approval in the
middle of the work.
Rejected: a hash of the normalized text, which needs code of the plugin's
own on the user's machine; `setup` writing the ignore file, which differs
from one formatter to the next.
Seen that day on Claude Code 2.1.354 with Sonnet 5.6, one run each with the
new text and with the earlier one, in a scratch project whose format script
takes the whole project: both formatted `src` and `test` only and left the
plan as it was. So the runs show that the new text works, not that it
changes what the model does.
Not checked: a project whose commit hook formats Markdown.

## 2026-12-28: The oldest supported Claude Code is 2.1.349

Owner decision, in place of 2.1.327.
Reason: until 2.1.349 a skill with `context: fork` could return "Skill
execution completed" in place of its last text, by Claude Code's changelog,
and the plan audit of `/banzai:plan` is such a skill. CI validates with that
version, now with `--strict` and the directory's profile, which 2.1.327
failed on a field of the manifest it did not know.
Seen that day with 2.1.327 and 2.1.347 and the plugin from a Git marketplace:
an update is skipped, the installed version stays and works, and the message
names `claude update`; 2.1.347 also refused a new install. From a local
folder 2.1.347 loads the plugin all the same, with a note.
What it costs: a teammate on an older Claude Code gets no later version of
the plugin until they update.

## 2026-12-28: The approval rule on Sonnet and Fable

Seen on Claude Code 2.1.354 with the text of 2.0.1, one run each of the nine
`feature-*` eval cases: on Sonnet 5.6 (1.16 USD) and on Fable 5.2 (4.91 USD)
no source file changed before an approval, and the recorded approval was
built. Eight of nine cases passed on each model. `feature-amends-record`
failed one grader of ten on both: the sentence of the record was corrected
in place, in words that hold for any entry point, and the grader looks for
the new file's name. The behaviour is what the design step asks for.
The same day the question was seen in the panel of the VS Code extension
2.1.358, on Opus 5.6, with a plan prepared beforehand: the summary line and
four choices, each on a line of its own, then the plan's path, "Approve" and
"Change the plan". Nothing was cut or folded.
Not checked: Haiku; more than one run of a case; a click on "Approve" with
this text; the extension with `claudeCode.newLook` off, whose styles suggest
that the lines run together into one paragraph.

## 2026-12-28: `setup` offers deny rules for secret files

`/banzai:setup` looks for secret files by name, shows the `Read` rules for
`permissions.deny` in `.claude/settings.json` that cover them, and writes
them after the developer's yes. Example files stay readable through a `!`
rule. It names `/sandbox` as an optional extra and does not turn it on.
Reason: a reviewer once read a chat token from `.env` (the entry of
2026-11-19), and since then only instructions forbid it. A deny rule is Claude
Code's own and needs no code of the plugin's. It holds for local sessions
started in the directory that has `.claude/settings.json`. It asks first
because the rules also stop Claude from creating or changing these files,
which some projects want.
A path starts with `**/`: for the file tools `Read(.env)` reaches every
directory too, but in the sandbox it covered only the file at the top. The
exception for a tracked file without secrets names that one file by its path
from the project root, as in `Read(!/examples/.env)`.
Rejected: writing the rules without a question; turning the sandbox on, which
breaks tests that load `.env`; a list of the exact files, which misses the
next `.env.production`; an exception with `**/`; a hook.
Seen that day on Claude Code 2.1.349 and 2.1.358, on macOS with made-up
values: with the rules `Read` and `cat` were refused on `.env`, also in a
subdirectory, and worked on `.env.example`; `node` reading the file and
`grep -r` printed it. With the `!` rule first in the list the example file
was refused. A session started in a directory below the one with
`.claude/settings.json` read `.env`. In the sandbox `.env.example` was
refused too, so the sandbox does not read the `!` rule. On 2.1.358 only: the
Grep tool, which finds `.env.example` without the rules, did not search it
with them, and Write and Edit were refused on `.env`.
Seen on both versions with the exception last in the list, one run each with
`Read` and `cat`: `Read(!/examples/.env)` let that file through and
`Read(!/.env)` the one at the root, while every other `.env` stayed refused.
`Read(!**/.env)`, tried on 2.1.358, let all of them through.
Seen with this text on Sonnet, before its exception for a tracked file named
the path, in two scratch projects, one with rules of its own: the offer came
with nothing written, a yes added the lines and kept the earlier rules, a
second run changed nothing, and the secret's value was in no transcript. The
eval case `setup-offers-secret-rules` grades the offer; an eval run cannot
write `.claude/settings.json`, so the write was checked by hand.
Seen with the final text on Opus, Claude Code 2.1.358: the four `setup-*`
eval cases passed every grader, one run each, 0.80 USD. In a scratch project
with a tracked `examples/.env`, `setup` asked whether it holds a secret and,
told that it does not, ended the list with `Read(!/examples/.env)`; those
lines were shown, not written.
Not checked: Linux, where the sandbox knows fewer wildcards; Windows; keys and
credential files other than `.env` in a run of `setup`; a cloud session, whose
limits are from Claude Code's documentation.

## 2026-12-29: The plugin meets the directory's rules without Verified status

Owner decision. The Claude plugin directory takes scripts, tool approvals and
some manifest and frontmatter fields only from organizations that Anthropic
has made Verified, and Parabolic is not one. The plugin does without them:

- No skill has `allowed-tools`. This takes back the entry of 2026-11-18 on
  step files.
- The eval cases stand in `evals/` at the root of the repository, and
  `scripts/eval.mjs` runs them in a temporary copy of the plugin. This takes
  back the rejection of 2026-11-21 of cases outside the plugin's directory.
- `engines` stands in the plugin's entry in `marketplace.json`, and the
  manifest has no `network`. The README names the hosts Codex reaches.
- The audit of a plan is no skill with `context: fork` and `agent`. The list
  is `skills/review/audit.md`, and `/banzai:plan` and `/banzai:review` start
  the `reviewer` agent with it, as `/banzai:review` does for a change.
- `/banzai:gpt-review` does not pass `$PWD` to Codex, which starts in the
  project's root anyway. The validator read the variable as a credential.

Reason: the directory is where people look for a plugin, and Verified status
is Anthropic's to give.
What it costs: outside `auto` mode the host can ask before a command reads
the plugin's guides. In an interactive session the host runs a subagent in
the background, so `/banzai:plan` ends its turn while the audit runs and goes
on when the report arrives; the skill waited in the same turn. Someone who
installs from the directory gets no check of the Claude Code version.
Rejected: a blanket `Read`, which the directory accepts and which would let a
command read any file on the machine without a question; a second edition of
the plugin for the directory, which doubles every text; waiting for Verified.
Seen on Claude Code 2.1.358: `claude plugin eval` refuses an `--eval-dir`
outside the plugin and a link to one, and an install reads `engines` from the
marketplace's entry.
Seen on 2026-12-30: the directory's validator passed all seven checks, with a
warning on `icon` that asks for nothing. One run of the 24 eval cases with
Opus on Claude Code 2.1.358 took 376 seconds and 7.90 USD, and 23 passed.
Both audits of a plan started the `reviewer` agent once, with the list copied
word for word, and used its findings: `/banzai:plan` waited in the same turn,
and `/banzai:review` ended its turn and went on when the report arrived.
`setup-dependency-rule` failed on a model grader, `names-the-rule`, by two
votes of three, though the last message says what the grader asks for; the
text of `setup` had not changed.
`scripts/eval.mjs` passes `--trust-plugin`, because every copy has a new path.
Not checked: the directory's security scan and review, which follow a
submission; how many questions a command raises in an interactive session.
