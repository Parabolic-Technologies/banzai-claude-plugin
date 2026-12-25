# The Banzai hook

One hook holds a session to your approval. This page says where it acts,
what it holds back, how an approval is recorded and what it does on each
hook event. What it does not see is listed under [Limits][limits] in the
repository's README.

The hook is about 800 lines of plain JavaScript in this directory, with no
dependencies; its code calls it the gate. Claude Code starts it as one
process per hook event. It reads the event as JSON and answers with at most
one JSON object.

## Where it acts

The hook acts in a project: a directory that has `documentation/work/`, with
every directory below it. Everywhere else it stays silent. A session has one
project, the nearest one at or above the directory it started in. A session
started above a project gets that project at its first file write there, or
at its first shell command run inside it, and no call is compared before
that. A second project that the same session reaches is not held.

A Git worktree inside the project, such as one under `.claude/worktrees/`,
is part of the project for a session that did not start in it: to the hook
its documents are source files too, and `/banzai:feature` cannot write a
plan there. So it is when Claude enters a worktree during a session, and in
a worktree session of the desktop app, where Claude Code names the main
checkout as the project. For planned work, start the session in the worktree
with `claude --worktree <name>`, and commit the files `setup` wrote before
that: a worktree without `documentation/work/` counts as the main project.
`/banzai:fix` is not held back in either case.

Whether Git ignores `.claude/worktrees/` decides what a session whose
project is the main checkout sees of a shell command or an MCP call that
changes a worktree. Without the line in `.gitignore`, the change is reported
under the worktree's directory name, also when another session made it there
in the meantime. With the line, which Claude Code's documentation advises,
the hook sees no such change, the session's own included. A write with a
file tool follows the same rules either way.

## What it holds back

To the hook, a source file is every file of the project except the files
under `documentation/` and the `CLAUDE.md` and `AGENTS.md` at its root. So
`package.json`, `.gitignore` and `.claude/settings.json` are source files
too.

- With no command typed, each source change asks you, and "Yes" covers that
  one change.
- After `/banzai:fix`, the session may change source files.
- After `/banzai:feature`, the file tools write no source file until the plan
  is approved.
- `/banzai:plan` gives no go-ahead and changes nothing above. Once a file
  tool has written its plan, the session is held to that plan as after
  `/banzai:feature`.

The hook behaves the same in every permission mode, `bypassPermissions`
included.

## A change through the shell or an MCP tool

A source change made through the shell or an MCP tool cannot be stopped
beforehand: Claude Code does not say which files such a call changed. In a
session where a source change can be held back, the hook takes Git's list of
changed and untracked source files before and after each such call and
compares what they hold. A change it would not have passed is remembered,
and the next shell command or MCP tool call shows you the changed files and
asks. ([Decision][found-after])

- "No" does not undo the change: revert it yourself.
- Until you accept it, each shell command and each MCP tool call asks again,
  except the desktop app's own task list and summary, and a `Monitor` or
  `PowerShell` call is refused.
- After you type `/banzai:fix`, the next such call drops the list without
  asking: in that session every source change passes.
- When the hook cannot compare a call, for example because Git fails, it
  says so with Git's error and asks in the same way; a plan can still be
  approved.
- The list and the command you typed belong to the session. `/clear` starts
  a new one: it does not ask about those changes, and you type the command
  again.

## The approval

**The click.** When a plan is ready, the model runs a shell command that
does nothing, `: banzai-request-approval <work>`. The hook answers it with
`ask`; its text quotes the plan's "For approval" lines and lists the files
your answer approves. The approval is recorded only when Claude Code reports
that this same call ran, which happens only after your "Yes". The question
rides on a shell command because that dialog shows a hook's text, and the
dialog of a file write hides it. ([Decision][approval-click])

**The dialog.** It shows up to five lines of at most 72 characters from the
plan's "For approval" section, and they come first in its text. When the
list of approved files is long, the terminal folds its end out of view. The
desktop app shows about three rows of the text and scrolls the rest.

**An approval means "these bytes".** The record holds the SHA-256 of
`plan.md`, of `requirements.md` when there is one, and of each decision
record the plan links to. It is valid while the same files with the same
hashes are on disk: unchanged files need no second click in a new session,
and a change to any of them ends the approval. Each record is sealed with an
HMAC under a key in the plugin's data directory, and a record without a
valid seal counts as absent. Approval records are kept in
`.banzai/approvals/` in the project, outside Git.
([Decision][these-bytes])

## With nobody to answer

In a run with nobody to answer (`claude -p`), every question of the hook is
refused. `/banzai:fix` still works. A plan cannot be approved, a run with no
command typed cannot change a source file with the file tools, and after a
change through the shell is found, the run's later shell and MCP calls are
refused.

## When the hook fails or does not run

When the hook itself fails before a tool call, it asks or refuses and does
not let the call pass unseen.

When the hook does not run at all, because hooks are switched off or Node.js
is missing, nothing is held back. `/banzai:feature` then says so and asks
you to approve the plan in a question dialog. That approval is not recorded,
and a run with nobody to answer stops before it changes source.

## What it does on each hook event

- `SessionStart`: gives the model the project's rules and names the newest
  works.
- `UserPromptExpansion`: notes the entry command you typed. A skill the
  model starts raises no such event, so a command counts only when you
  typed it.
- `PreToolUse`: before a file tool, a shell command or an MCP call it gives
  no decision, or answers `ask` or `deny`. It never answers `allow`, so
  Claude Code's own permission rules still apply.
- `PostToolUse`, `PostToolUseFailure`: learns that a call it asked about
  ran, which means you answered "Yes", and compares the project's source
  files with what they held before the call.

[DECISIONS.md][decisions] gives the reason for each design choice and what
was rejected.

[limits]: https://github.com/Parabolic-Technologies/banzai-claude-plugin#limits
[decisions]: https://github.com/Parabolic-Technologies/banzai-claude-plugin/blob/main/DECISIONS.md
[approval-click]: https://github.com/Parabolic-Technologies/banzai-claude-plugin/blob/main/DECISIONS.md#2026-11-17-the-approval-click-is-the-hooks-answer-to-a-no-op-shell-command
[these-bytes]: https://github.com/Parabolic-Technologies/banzai-claude-plugin/blob/main/DECISIONS.md#2026-11-17-an-approval-is-bound-to-file-contents-and-kept-in-the-project
[found-after]: https://github.com/Parabolic-Technologies/banzai-claude-plugin/blob/main/DECISIONS.md#2026-11-17-shell-and-mcp-changes-are-detected-then-asked-about
