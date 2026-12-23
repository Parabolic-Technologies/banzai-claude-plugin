# Banzai

**Spec-driven development for Claude Code: a plan before the code, an
independent review after it, and every document kept in your repository as
Markdown.**

Banzai is a Claude Code plugin for developers who want the agent to work
from a spec and a plan, want its change checked by a reviewer that did not
write it, and want to choose, task by task, how closely they supervise it.

## Commands

You type every command yourself. The model can start one only when your
message names it with its slash, and the hook does not count that as typed.

| Command                           | Use it for                                                        |
| --------------------------------- | ----------------------------------------------------------------- |
| `/banzai:setup`                   | Prepare a project, once.                                          |
| `/banzai:fix <what to change>`    | A small, direct change with no plan.                              |
| `/banzai:feature <what to build>` | Planned work: plan, your approval, code, tests, report.           |
| `/banzai:auto <what to build>`    | Planned work with no approval: plan, code, review, fixes, report. |
| `/banzai:plan <what to build>`    | Prepare planned work: questions, plan, plan audit. No code.       |
| `/banzai:review [work]`           | An independent review of a finished change, or of a plan.         |
| `/banzai:gpt-review [work]`       | A second review by an OpenAI GPT model.                           |
| `/banzai:epic <mode>`             | Work too large for one plan, split into stages and packages.      |

You pick how closely you supervise each task by the command you type:

- **Human in the loop**, `/banzai:feature`: one click in a dialog that
  quotes the plan approves it, and the file tools write no source file
  until then.
- **Human on the loop**, `/banzai:auto`: it asks up to four questions at
  the start, has an independent reviewer check the plan and the finished
  change, fixes the blocker and major findings and reports in its last
  message.

`/banzai:plan` prepares work for either: it asks until the request is
settled, writes the requirements and the plan, has an independent reviewer
audit the plan and builds nothing.

## Quick start

In your project's directory:

```bash
claude plugin marketplace add Parabolic-Technologies/banzai-claude-plugin
claude plugin install banzai@parabolic-plugins --scope project
```

Then start Claude Code there, type `/banzai:setup` once, and give it a first
piece of work:

```text
/banzai:feature let the greet CLI print the greeting in upper case
```

Planned work is written down in your project as ordinary Markdown: each
work has a directory under `documentation/work/` with its requirements,
plan, report and review, and decision records live in
`documentation/decisions/`. You can read, diff and commit them with the
code, and a new session continues a work from them.

## Requirements

- Claude Code 2.1.327 or later.
- Node.js 22 or later on your `PATH`. Without Node.js the hook does not run
  and nothing is held back.
- A project in Git. The hook finds changes made through the shell by asking
  Git.
- For `/banzai:gpt-review` and `/banzai:review --with-gpt` only: OpenAI's
  Codex CLI on your `PATH`, logged in with `codex login`.

## What the plugin runs and writes

- **One hook**, plain JavaScript with no dependencies. Claude Code starts
  it with `node`, one process per hook event: at session start, when you
  type a slash command, and before and after a file tool, a shell command
  or an MCP call. It reads the event, the work's documents and the
  project's source files, and it runs `git` to list the changed and
  untracked files. It opens no network connection.
- **The hook's own files**: approval records under `.banzai/approvals/` in
  your project, and session state, with the key that seals those records,
  in the plugin's data directory.
- **The commands** have Claude write the work's documents, and the code
  where the command allows it, and run your project's own checks and Git.
  `/banzai:setup` adds `.banzai/` to `.gitignore`, enables the plugin and
  names its marketplace in `.claude/settings.json`, creates the two
  documentation directories and asks before it writes anything into your
  `CLAUDE.md` or `AGENTS.md`. It installs nothing.
- **The reviewer agent** reads the project and runs its local checks. Its
  tools are `Read`, `Grep`, `Glob` and `Bash`, with no file-writing tool,
  and it calls no external or deployed system unless you allow a live
  check.
- **`/banzai:gpt-review`** and **`/banzai:review --with-gpt`** run OpenAI's
  Codex CLI, which you install and log in to yourself, in its read-only
  sandbox. Codex sends what it reads to OpenAI under your login:
  `chatgpt.com` and `auth.openai.com` with a ChatGPT login. The sandbox
  stops writes, not reads, and applies to the shell commands the model
  runs: in a project you have trusted in Codex, the commands of MCP
  servers run outside it. No other part of the plugin starts Codex.
  `/banzai:gpt-review` writes no file in your project; with `--with-gpt`
  the review records the findings of both readers in `review.md`.

The plugin bundles no MCP server and no executable. Its `evals/` folder
holds the maintainers' eval cases, and nothing in it runs in your sessions.

## Limits

The hook stops mistakes, not attacks, and it is not a sandbox. A change
through the shell or an MCP tool cannot be stopped beforehand; it is found
after the call and shown to you. Plan approvals, checks and reviews are no
guarantee that a change is correct. Read the diff before you commit.

## More

The full documentation, the install steps and the reason for each design
choice are in the
[repository](https://github.com/Parabolic-Technologies/banzai-claude-plugin#readme).

Owned by Parabolic Technologies, Inc. ("Parabolic"). Licensed under the
[Apache License, Version 2.0](LICENSE); see [NOTICE](NOTICE).
