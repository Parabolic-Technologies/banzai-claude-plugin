# Changelog

All notable changes to the Banzai plugin are listed here. Versions follow
[Semantic Versioning](https://semver.org/). A change to a command name
or to the document layout is a breaking change. When an update asks something
of you, its section opens with "Action needed".

## 2.0.3 - 2026-12-30

### Changed

- The plugin meets the rules that the Claude plugin directory has for
  organizations without Verified status, as far as its validator named them.
- The commands no longer approve tools for themselves. Outside auto mode
  Claude Code can ask before `/banzai:feature`, `/banzai:epic`,
  `/banzai:plan`, `/banzai:review` or `/banzai:gpt-review` reads the
  plugin's own guides, and before `git hash-object`.
- `/banzai:plan` and a `/banzai:review` of a plan start the reviewer agent
  directly, in place of the hidden skill `audit`. Where Claude Code runs it
  in the background, the command goes on when its report arrives.
- The oldest supported Claude Code stands in the marketplace's entry and no
  longer in `plugin.json`.

### Removed

- The maintainers' eval cases are no longer part of an installed plugin.

## 2.0.2 - 2026-12-28

### Action needed

- Once in a project that is already set up: run `/banzai:setup` again if you
  want the deny rules for secret files, and answer yes to its question.
  Until then the project's settings stay as they are.

### Added

- `/banzai:setup` finds secret files such as `.env` by name, without opening
  them, and offers `Read` deny rules for them. It adds the rules to
  `.claude/settings.json` after your yes and keeps the rules that are there.
  Example files such as `.env.example` stay readable.
- With the rules, Claude's file tools and the shell commands that Claude
  Code recognizes, such as `cat`, cannot read these files, and the file
  tools cannot create or change them. A script that opens a file itself, or
  `grep -r` over its directory, still reads it.
- The README says where the rules do not apply: a session started below the
  directory that holds `.claude/settings.json`, some cloud sessions, and
  Codex.

## 2.0.1 - 2026-12-28

### Action needed

- On each machine: update Claude Code to 2.1.349 or later with
  `claude update`. An older one keeps the version of the plugin it has and
  refuses a new install. It can also end the plan audit of `/banzai:plan`
  without its findings.
- Once in a project whose commit hook or editor formats Markdown: add
  `documentation/` to the formatter's ignore file. Until then a formatter can
  change an approved `plan.md`, and `/banzai:feature` asks for the approval
  again.

### Changed

- The oldest supported Claude Code is 2.1.349; it was 2.1.327.
- `/banzai:review` of paths or of a Git range names the checks that need a
  work's documents under "Not checked".

### Fixed

- `/banzai:feature` keeps the project's formatter away from
  `documentation/`, and a new `plan.md` is laid out the way Prettier leaves
  it. A formatter's run used to end the approval in the middle of the work.
- `/banzai:gpt-review` and `/banzai:review --with-gpt` search Codex's whole
  log for the names of the files Git ignores. They could say that none was
  read when a search or a later line of a command had read one.

## 2.0.0 - 2026-12-25

### Action needed

- The hook is gone. Nothing holds Claude's file tools back any more: that no
  source changes before you approve the plan is now an instruction in
  `/banzai:feature`, not a lock. If you relied on the lock, start in plan
  mode or add a permission rule that asks before `Edit`.
- Without a typed command the plugin no longer asks about a source change.
  Claude Code's own permission rules decide.
- An approval that an earlier version recorded does not count. A work that
  is not finished asks for its approval once more.
- Once in a project: you can delete the `.banzai/` directory and its line in
  `.gitignore`. Nothing reads them.

### Added

- The approval is recorded in the work's `report.md`: the date, your name from
  Git, your words and the Git hash of each approved file. Once committed, it
  holds in a new session, on another machine and in a cloud session, while
  those files stay the same.
- `/banzai:feature` can take the approval from your next message, or from a
  decision card, where a session has no question dialog.
- `/banzai:review` checks that the plan and the requirements are the ones
  you approved.
- The README says how to add the plugin for cloud sessions and the threads
  of a Claude Code project.

### Changed

- The question that asks for your approval offers "Approve" and "Change the
  plan". It replaces the dialog of a shell command.
- `/banzai:setup` no longer touches `.gitignore`.

### Removed

- The hook, with its approval records and its session state. The plugin now
  runs no code of its own, and Node.js is no longer required.

## 1.8.0 - 2026-12-25

### Action needed

- `/banzai:auto` is removed. On each machine there is nothing to do: after
  the update Claude Code no longer knows the command. Build planned work
  with `/banzai:feature <what to build>`, or with `/banzai:plan` first for
  an audited plan, then `/banzai:review <work>` and
  `/banzai:fix <findings>`. A work that `/banzai:auto` started goes on
  with `/banzai:feature <work>`, which asks you to approve its plan.
- Once in a project: take `/banzai:auto` out of your own documents that
  name it, such as the instructions file, a README under `documentation/`
  or an epic's brief. Until then a session that reads one may name a
  command that no longer exists.

### Changed

- The plugin's description and both READMEs name one way to build planned
  work: a plan that you approve with one click before the code.
- The README is shorter. Where the hook acts, what it holds back and how an
  approval is recorded is now in the hook's own README,
  `plugins/banzai/hooks/README.md`, which ships with the plugin.

### Removed

- `/banzai:auto`, which built planned work with no approval of the plan.
  Planned work now always waits for your click in the approval dialog, so
  a run with nobody to answer cannot build it.
- `/banzai:plan`, `/banzai:epic next`, `/banzai:setup` and the hook's text
  at session start no longer name the command.

## 1.7.5 - 2026-12-23

### Added

- `/banzai:review <work> --with-gpt` has two readers work at the same
  time: the plugin's reviewer and an OpenAI model that the Codex CLI
  runs, as in `/banzai:gpt-review`. The session checks the findings of
  both, and `review.md` records them as one review, each finding with who
  found it. The flag sends the project's files to OpenAI under your Codex
  login and needs the Codex CLI, logged in. Without the flag a review
  starts no Codex.

## 1.7.4 - 2026-12-22

### Changed

- A session that gets a whole `/banzai:` command as pasted text, which
  Claude Code does not run, says so and shows the command to type. Before,
  a session could do the command's work without its skill.
- The README is exact in three places: the approval dialog names the
  costliest choices and says where the rest are listed when they do not
  all fit; a change that a command makes after its call returned, in the
  background, is not found; and what a session of the main checkout sees
  of a change in a worktree below it depends on whether Git ignores
  `.claude/worktrees/`.
- `/banzai:gpt-review` and both READMEs say that Codex's read-only sandbox
  applies to the model's shell commands only: in a project you have
  trusted in Codex, the commands of MCP servers run outside it.

## 1.7.3 - 2026-12-21

### Added

- `/banzai:plan --no-audit <what to build>` leaves out the plan audit, and
  so does a request that asks for that in words. The last message says
  that the plan was not audited and names `/banzai:review <work>`, which
  audits it. Without the flag the command audits the plan as before.

## 1.7.2 - 2026-12-21

### Changed

- The last message of `/banzai:auto` and of `/banzai:feature` says what to
  try by hand, in one to three steps with what each showed, and names up to
  three places worth reading: those where a mistake would be costly to
  reverse, each with its file and line.
- After a plan, `/banzai:gpt-review` names `/banzai:feature <work> <what
  to correct>` as the next command, and `/banzai:plan` only when a
  correction closes a blocker or changes a requirement. Before, it named
  `/banzai:plan` for every plan.

## 1.7.1 - 2026-12-21

### Changed

- The README says how the hook treats a Git worktree inside the project,
  and to start planned work there with `claude --worktree <name>`.

### Fixed

- When the hook cannot compare a shell command or an MCP call, its notice
  and its dialog say that source files may have changed and give the reason,
  such as Git's own error. Before, they said that source files had changed.
- A plan can be approved while Git fails in the project. Before, the
  approval command was refused each time, whatever you accepted.
- `/banzai:review` of a finished change gives its reviewer the rule of
  1.6.0 on a claim that something never happens: a search that finds
  nothing does not prove it. Until now only the audits of `/banzai:auto`
  and `/banzai:gpt-review` had it.

## 1.7.0 - 2026-12-17

### Added

- `/banzai:gpt-review [work]`: a second review of a finished change or of
  a plan by an OpenAI model, through OpenAI's Codex CLI in its read-only
  sandbox. It sends the files that Codex reads to OpenAI. The session
  checks every finding, says which ones `review.md` already has, and
  writes no file. It needs the Codex CLI on your `PATH`, logged in; no
  other command uses it.
- `plugin.json` lists the hosts that Codex reaches under `network.hosts`.

### Changed

- A plan whose choices do not fit the five lines of "For approval" names
  there the ones that would cost the most to change, and its last line
  says where the documents list every choice. A plan audit takes a choice
  listed there as named.

## 1.6.1 - 2026-12-16

### Changed

- `/banzai:epic start` that drafts a brief ends a stage only where you have
  to try or see the result yourself. A gate says that the stage's packages
  are done and lists what you try or see, nothing else. A goal with no
  such point becomes one stage, whose gate is your look at the whole
  result. Any other result that a file or a command shows is a "Done
  when" item of a package.
- It no longer asks where a gate falls or how a package is committed,
  reviewed or merged, and the brief says that only where your request
  does. With nothing left to ask, it writes the epic's files at once.
- `/banzai:epic gate <N>` says what you are to try for an item that waits
  for you.

## 1.6.0 - 2026-12-15

### Action needed

Once in each project that has decision records, while no approved plan is
being built (an edit of a record that a plan links to ends its approval):

- Move a rule that must still hold from another section of an accepted
  record, such as "Consequences", into its "Decision" section, and add a
  dated line under "Amendments". Left where it is, the rule no longer binds
  later work. The format did not change: nothing else in a record needs an
  edit.
- Compare the project's own rules for records, such as those in
  `documentation/decisions/README.md`, with the changes below. A rule that
  an accepted record is never edited contradicts them. While it stays,
  Claude reads two opposite instructions and may follow either.

### Changed

- A new decision record says what a later addition of the same kind must
  follow, such as a new field of a stored format, so that a work which
  adds one under that rule does not have to replace the record.
- Only the "Decision" section of a decision record binds later work. A new
  record leaves values, versions and lists to the code.
- A sentence of an accepted record that a work makes untrue, while its
  decision stands, is corrected without a question: the plan's "For
  approval" section names the amendment, and your approval of the plan
  accepts it. One found while an approved plan is built is corrected once
  the work's report is complete, and the report names it. `/banzai:fix`
  corrects such a sentence and names it in its report. Before, each
  amendment waited for your yes.
- A choice gets a decision record only when undoing it would mean moving
  stored data, making users or other systems adapt, reworking many files or
  taking back access or data. Any other choice is named in the plan's "For
  approval" section.
- A work that replaces a choice of an accepted record which is cheap to
  undo, such as a wait or a limit, amends the record. Before, it wrote a
  second record and waited for your yes.
- A review tries a record's check with a breach made by mistake. A way
  round the check that has to be written on purpose is no finding.
- A review that ends in `pass` says that the work can go as it is. A review
  after a `pass` checks the fixes made since and reports a new finding
  only when it is a `blocker` or a `major`.
- A review does not take a search that finds nothing as proof that
  something never happens, such as "no code reads this column": it runs
  the code and looks at what it does, or says that only a search held
  the claim.
- `/banzai:auto <work>` corrects the plan for the findings a plan audit
  left open that have one right correction, and stops only at a `blocker`
  that needs your choice. Before, it stopped at every `blocker` that
  `/banzai:review <work>` recorded.
- `/banzai:auto` that meets a conflict with an accepted decision record
  while it builds changes neither the record nor the source it rules, and
  names the conflict in its last message.
- The hook's notice and dialog say that source files changed during a tool
  call, where they said the call changed them.

### Fixed

- A shell or MCP change inside a Git submodule is found when the repository
  tells Git to ignore changes there (`submodule.<name>.ignore`,
  `diff.ignoreSubmodules`).

## 1.5.0 - 2026-12-09

### Added

- `/banzai:review <work>` on a work that is not built yet has an
  independent reviewer audit its plan and records the findings in
  `review.md`, where it stopped before. It corrects nothing. To have a plan
  from `/banzai:feature` checked before you approve it, answer "No" in the
  approval dialog and type the command.

### Changed

- `/banzai:feature <work>` corrects the plan for the findings a plan audit
  left open, or asks you about them, before it asks for the approval.

## 1.4.3 - 2026-12-08

### Changed

- An accepted decision record whose decision stands is amended in place
  after your yes, with a dated line under "Amendments". The commands ask
  before a work makes a sentence of an accepted record untrue.

### Fixed

- `/banzai:review` starts its reviewer before it opens the changed files or
  runs a check.

## 1.4.2 - 2026-12-07

### Changed

- `/banzai:auto` records a decision you settle in its questions as an
  accepted decision record before the plan. When the plan audit cannot
  start, it audits the plan itself and says that audit was not independent.
- `/banzai:epic next` starts the command for a package in progress with
  the name of its work, so the command continues that work.
- The README says that after `/clear` the hook no longer asks about source
  changes that waited for your acceptance, and that you type the command
  again.

### Fixed

- A session started above its project no longer reports a tool call that
  could not be compared after a shell command takes it into the project.
- `/banzai:feature` recognises a work typed as its path or as the path of
  its plan, in quotes or followed by a comma.
- On a file system that does not tell cases apart, a `Documentation/`
  directory holds the project's documents: a plan there can be written and
  approved.

## 1.4.1 - 2026-12-01

### Changed

- `/banzai:plan` marks the option it recommends in each question, and words
  every option in the language you write in.
- `/banzai:epic next` also names `/banzai:auto` for building a package.

## 1.4.0 - 2026-12-01

### Added

- `/banzai:plan <what to build>` prepares planned work and builds nothing.
  It asks until the request is settled, in up to six dialogs of four
  questions, writes `requirements.md` and `plan.md`, has an independent
  reviewer audit the plan and lists the result in its last message. For a
  request too large for one plan it prints a `/banzai:epic start` command
  to copy. `/banzai:feature <work>` or `/banzai:auto <work>` then builds
  the work.

### Changed

- `/banzai:auto <work>` stops before any source change when an earlier plan
  audit of the work left a blocker open and the request does not decide it.
- `/banzai:feature <work>` settles a finding that an earlier plan audit of
  the work left open with you before it asks for your approval.
- `/banzai:review <work>` keeps the plan audit that `/banzai:plan` or
  `/banzai:auto` recorded in `review.md`, and stops for a work that has no
  `report.md`.

## 1.3.0 - 2026-11-30

### Added

- `/banzai:setup` shows how to check a dependency rule your project
  states, such as a layer that imports nothing from another, when no check
  fails on it: the configuration lines and the command, with the rule as
  an error. It proposes no rule of its own, installs nothing and changes
  no configuration.
- A decision record names its check: what fails when code leaves the
  decision (a lint rule, a test, a type, a schema), or "review only" and
  why. A plan adds a check the project lacks, and `/banzai:review` and the
  audits of `/banzai:auto` report one that is missing or does not fail on
  a breach. A record without the line stays valid.
- The plugin's folder has a README of its own: the commands, the
  requirements, and what the plugin runs and writes.

### Changed

- `/banzai:review` starts the plugin's own reviewer agent, which has no
  file-writing tool. Before, its reviewer was a general subagent.
- The plugin's manifest names the plugin's icon and declares that the
  plugin reaches no network host.

### Fixed

- `/banzai:auto` states that no source or test file changes before the
  plan audit has ended. A run on Sonnet had written them together with
  the plan.
- An entry command typed in a session that started above its project
  counts once the project is found. Before, it was lost, and every source
  write there asked.
- A source change that waits for your acceptance is no longer accepted
  without a dialog when you name approved work in `/banzai:feature` or put
  an approved plan back as it was: the next shell command or MCP call
  still asks about it.
- A decision record whose file name has letters outside ASCII is part of
  the approval of a plan that links to it: the dialog names it, and a
  change to it ends the approval.

## 1.2.2 - 2026-11-23

### Changed

- The plugin's manifest declares Claude Code 2.1.327 or later, the minimum
  the README already names.
- The README says what to do with finished works, and that a change made
  by a shell command or an MCP call you cancel with `Esc` is not found.

### Fixed

- A typed `/banzai:feature`, `/banzai:fix` or `/banzai:auto` no longer
  drops the source changes that wait for your acceptance. After
  `/banzai:feature` the hook still asks about them; where changes pass, as
  after `/banzai:fix`, they are dropped at the next call.
- `/banzai:feature` and `/banzai:auto` name a new work with ASCII letters
  and digits only, so a request in another language no longer yields a
  work the hook does not recognise.

## 1.2.1 - 2026-11-23

### Changed

- The README starts with a quick start and explains how the plugin works:
  its skills, the reviewer agent, the hook's events, the approval click and
  how a change through the shell or an MCP tool is found.

### Fixed

- When a work was already approved and a source change still waited for
  your acceptance, the approval command told the model that a dialog would
  ask you about the change, and none came. It now answers that the work is
  already approved.

## 1.2.0 - 2026-11-22

### Added

- A size limit for source and test files in planned work: the one your
  `CLAUDE.md` or `AGENTS.md` names, or 500 lines. A plan keeps files within
  it, and a file that is already past it does not get longer: new code
  goes into another file, or the file is split first. The audits of
  `/banzai:auto` check it, and a breach in a finished change is a major
  finding there and in `/banzai:review`. Files that a tool generates and
  data files are exempt.
- `/banzai:setup` offers to record a size limit in your instructions file.
  It also recommends a linter when the project has none: the commands that
  install and run it and a starting configuration that limits the size of
  a file and the complexity and length of a function. When the project's
  linter lacks such a limit or only warns, it shows the lines that set it.
  It installs no linter and changes no configuration.
- When the hook does not run, because hooks are switched off or Node.js is
  missing, `/banzai:feature` says so and asks you to approve the plan in a
  question dialog. That approval is not recorded, nothing is held back,
  and a run with nobody to answer stops before it changes source.

### Changed

- A source change that waits for your acceptance is shown in the dialog of
  the next MCP tool call as well as of the next shell command, and allowing
  the call accepts it. Before, MCP calls were refused until you had
  accepted it. A `Monitor` or `PowerShell` call is still refused.
- The README names Node.js 22 or later as the minimum, where it named
  Node.js 26 LTS. The tests run on Node.js 22, 24 and 26.
- After `/banzai:auto`, and after `/banzai:fix` while no planned work is
  attached, the hook no longer compares the project around a shell command
  or an MCP call, because every change passes there. A call takes about 30
  to 50 ms less.
- The plugin's description and the README lead with what a piece of work
  leaves in your repository.

## 1.1.0 - 2026-11-20

### Added

- `/banzai:auto <what to build>`: planned work with no approval of the
  plan. It asks its questions once, in one dialog at the start, has the
  plan and the finished change audited by an independent reviewer, fixes
  the blocker and major findings and reports in its last message. For a
  decision that is costly to reverse and that one question cannot settle,
  it stops and names `/banzai:feature`.

### Changed

- After `/banzai:auto` the session may change source files, and a plan
  written in it needs no approval. `/banzai:feature <work>` typed
  afterwards asks for the approval again.
- The approval dialog shows the plan's lines first.

### Fixed

- In the desktop app the hook no longer refuses the app's own task list
  and summary calls.

## 1.0.5 - 2026-11-19

### Changed

- `/banzai:review` stays inside the working copy. The reviewer runs local
  checks only and calls no external or deployed system. Claims that need
  one are listed as not checked, and you are asked before any live check.
  Name the systems in the request to allow live checks from the start.

## 1.0.4 - 2026-11-19

### Added

- `/banzai:epic start` accepts a goal instead of a brief. The command
  reads the project, asks what changes the scope, the order or the split
  (at most two question dialogs of four questions), writes the brief,
  tracker and log, and shows the plan. You change the brief by saying what
  to change. A choice nobody asked you about is marked `(proposed)`. A
  brief you bring is still stored as given.

### Changed

- A `/banzai:epic` request that names no mode and describes new work runs
  `start`. An empty request still runs `next`.

## 1.0.3 - 2026-11-19

### Changed

- The commands read a project's `AGENTS.md` as well as its `CLAUDE.md`.
  `/banzai:setup` records commands in `AGENTS.md` when the project has no
  `CLAUDE.md`, instead of creating one.

## 1.0.2 - 2026-11-19

### Added

- The README describes installing the plugin for all your projects with
  `--scope user`.

### Changed

- The approval dialog lists the files that "Yes" approves one per line, and
  both dialogs mark each file with a bullet.

## 1.0.1 - 2026-11-18

### Changed

- At session start the hook tells Claude that only a typed command counts,
  not one started through the Skill tool.
- `/banzai:feature` records only decisions that are costly to reverse, and
  asks what to change when a "No" does not say, instead of showing the same
  plan again.
- An icon, keywords and fuller descriptions in the plugin listing.

## 1.0.0 - 2026-11-18

The first version of the plugin. It needs Claude Code 2.1.327 or later and
Node.js 26 LTS or later.

### Added

- Five commands that the developer types: `/banzai:setup`, `/banzai:fix`,
  `/banzai:feature`, `/banzai:review` and `/banzai:epic`.
- A hook that asks the developer before source files change: each change
  asks when no command was typed, `/banzai:fix` opens the session for direct
  changes, and after `/banzai:feature` the file tools write no source file
  before the plan is approved.
- Plan approval with one click, in a dialog that quotes the plan's "For
  approval" section and names the approved files. The approval is bound to
  the content of those files and ends when one of them changes.
- Detection of source changes made through the shell and other tools. Such
  a change is found after the call and shown to the developer in the dialog
  of the next shell command.
- An independent review by a reviewer with fresh context, checked again
  before it is reported.
- Epic documents for large work split into stages and packages.
