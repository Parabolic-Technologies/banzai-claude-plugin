# Banzai

**Spec-driven development for Claude Code: a plan before the code, an
independent review after it, and every document kept in your repository as
Markdown.**

- **You approve the plan first.** `/banzai:feature` writes a plan and asks for
  your approval. The model is told to change no source file until you give it.
- **A fresh reviewer checks the change.** `/banzai:review` starts a reviewer
  that has not seen the conversation and has no file-writing tool.
- **The record stays.** Requirements, plan, report and review are Markdown
  files in your project that you can read, diff and commit with the code.

Banzai is seven slash commands, written as plain instructions. It runs no code
of its own: no hook, no server, no script.

Compared with Claude Code's plan mode: the plan is a file in your project, and
your approval of it still holds in a new session.

## Quick start

You need Claude Code 2.1.349 or later and a project in Git. In the project's
directory:

```bash
claude plugin marketplace add Parabolic-Technologies/banzai-claude-plugin
claude plugin install banzai@parabolic-plugins --scope project
```

Then start Claude Code there, type `/banzai:setup` once, and give it a first
piece of work:

```text
/banzai:feature let the greet CLI print the greeting in upper case
```

![A shortened /banzai:feature session in a terminal, in four steps. You type the command and what to build. The model reads the code and writes plan.md. A question quotes the plan, names its file, and offers Approve and Change the plan. After Approve the model changes the code and the tests, runs npm test, writes report.md and names the review command.](assets/feature-demo.svg)

[Install and set up](docs/install.md) covers all your projects, a team, the
cloud, what `setup` writes and how to uninstall.

## Commands

You type every command yourself, with its full name: a bare `/review` or
`/plan` is a different command.

| Command                           | Use it for                                                        |
| --------------------------------- | ----------------------------------------------------------------- |
| `/banzai:setup`                   | Prepare a project, once.                                          |
| `/banzai:fix <what to change>`    | A small, direct change with no plan.                              |
| `/banzai:feature <what to build>` | Planned work: plan, your approval, code, tests, report.           |
| `/banzai:plan <what to build>`    | Prepare planned work: questions, plan, plan audit. No code.       |
| `/banzai:review [work]`           | An independent review of a finished change, or of a plan.         |
| `/banzai:gpt-review [work]`       | A second review by an OpenAI GPT model.                           |
| `/banzai:epic <mode>`             | Work too large for one plan, split into stages and packages.      |

`[work]` is the name of a work's directory, such as
`261118-greet-upper-case`. [The commands in detail](docs/commands.md) goes
through each command step by step.

Which command to type for a task, and what happens after it:

[![How to work with Banzai. Four routes by task: /banzai:fix for a small, clear change; /banzai:feature for a clear request worth a plan; /banzai:plan first when the request is still vague; /banzai:epic when it is too large for one plan. Planned work moves from request to plan, your approval, build and an independent review. The documents stay in your repository.](assets/ways-of-working.svg)](assets/ways-of-working.svg)

## What a piece of work leaves behind

```text
documentation/
├── decisions/                decision records
└── work/
    └── 261118-greet-upper-case/
        ├── requirements.md   what must be true when it is done
        ├── plan.md           how it will be built
        ├── report.md         your approval, what was built, how it was checked
        └── review.md         what the reviewer found
```

A new session continues a work from these files, and they need no plugin to be
read. Your approval is recorded with the hash of each file you approved, so it
holds in a new session as long as those files are committed and stay the same.

## Limits

- Nothing technical holds the model to the plan. The commands are
  instructions, and a model can fail to follow them. Look at `git status`
  when it matters that nothing changed yet. When you want a lock, start in
  Claude Code's plan mode, or add a permission rule that asks before `Edit`;
  some cloud sessions [do not apply such rules](docs/install.md#in-the-cloud).
- Plan approvals, checks and reviews are no guarantee that a change is
  correct. Read the diff before you commit.
- `/banzai:gpt-review` and `/banzai:review --with-gpt` send the files that
  Codex reads to OpenAI. No other part of the plugin starts Codex.
- The deny rules that `setup` offers for secret files do not stop every read
  of such a file.

[Limits](docs/limits.md) has the full list, with what the deny rules and
Claude Code's sandbox cover and where an approval ends.

## More

- [The commands in detail](docs/commands.md)
- [Install and set up](docs/install.md)
- [Limits](docs/limits.md)
- [DECISIONS.md](DECISIONS.md): a dated log of the design choices, oldest
  first, each with its reason and what was rejected. Early entries describe
  parts that were removed since.
- [Changelog](CHANGELOG.md)

## Community

Report reproducible problems through
[GitHub Issues](https://github.com/Parabolic-Technologies/banzai-claude-plugin/issues).
To contribute, read [Contributing](.github/CONTRIBUTING.md). Report
vulnerabilities through the [security policy](.github/SECURITY.md).

## Author and license

Owned by **Parabolic Technologies, Inc. ("Parabolic")**.
Created by [Alexander Torosh](https://github.com/alexander-torosh).
Contact: [alexander@parabolic.io](mailto:alexander@parabolic.io).
Source: [Parabolic-Technologies/banzai-claude-plugin](https://github.com/Parabolic-Technologies/banzai-claude-plugin).

Banzai is licensed under the [Apache License, Version 2.0](LICENSE).
See [NOTICE](NOTICE), [third-party information](THIRD_PARTY_NOTICES.md),
[Terms of Use](TERMS_OF_USE.md), and [Names and Logos](TRADEMARKS.md).
Using Banzai does not require open-sourcing your own project. Community
participation follows the [Code of Conduct](.github/CODE_OF_CONDUCT.md).
