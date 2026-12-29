# Install and set up

Banzai takes two steps: install the plugin, then type `/banzai:setup` once in
each project. This page has both, the steps for a team and how to uninstall.

## Requirements

- Claude Code 2.1.349 or later.
- Git, and a project in Git.
- For `/banzai:gpt-review` and `/banzai:review --with-gpt` only: OpenAI's
  Codex CLI on your `PATH`, logged in with `codex login`. No other command
  uses it.

Banzai was built and checked in the terminal client on macOS. In the VS Code
extension only the question that asks for your approval was checked, with the
extension's new look on: it shows the plan's lines in full. Other IDE
extensions and Windows have not been checked.

## Install

Choose one of the two scopes. The first command, which makes the marketplace
known to Claude Code, is the same for both.

### For one project

In the project's directory:

```bash
claude plugin marketplace add Parabolic-Technologies/banzai-claude-plugin
claude plugin install banzai@parabolic-plugins --scope project
```

### For all your projects

```bash
claude plugin marketplace add Parabolic-Technologies/banzai-claude-plugin
claude plugin install banzai@parabolic-plugins --scope user
```

With a user install the commands are available in every project. Planned
work needs `documentation/work/` there, which `setup` creates.

### In the cloud

A cloud session, a thread of a Claude Code project included, does not load
the plugins you installed on your computer or the marketplace that a
repository's settings name. Add the plugin to your claude.ai account
instead: open [Customize > Plugins](https://claude.ai/customize/plugins),
add the marketplace `Parabolic-Technologies/banzai-claude-plugin` and turn
the plugin on. An account's plugins belong to one organization, so do it in
the one you work in. Sessions you start after that load it.

A cloud thread of a project does not apply the permission rules in a
repository's `.claude/settings.json`, and neither does a cloud session with
several repositories. The rules `setup` offers for secret files, or a rule
that asks before `Edit`, hold nothing there.

### In a thread of a Claude Code project

A command sent as a message in a project's thread arrives as plain text and
does not start by itself. Claude can still read the command's `SKILL.md` and
follow it: seen in cloud threads with `/banzai:review --with-gpt`, which
handed the review to a Mac, and with the first step of `/banzai:feature`.
The other commands have not been checked there.

## Set up a project

Start Claude Code in the project and type `/banzai:setup`. It prepares the
project once and is safe to run again. It:

- enables the plugin and names its marketplace in `.claude/settings.json`;
- creates `documentation/decisions/` and `documentation/work/`;
- offers to record the project's build, test, lint and format commands and a
  size limit for source and test files in your `CLAUDE.md`, or in your
  `AGENTS.md` when there is no `CLAUDE.md`, and asks before it writes them;
- offers `Read` deny rules for the secret files it finds by name, such as
  `.env`, and asks before it adds them to `.claude/settings.json`. Example
  files such as `.env.example` stay readable. See [Limits](limits.md) for what
  these rules do not stop.

It also gives advice and writes nothing for it: a linter when the project
has none, the configuration lines that limit the size of a file and the
complexity and length of a function when your linter lacks such a limit or
only warns, and a check for a dependency rule that your instructions or
accepted decision records state.

Apart from the files named above, it installs nothing and changes no
configuration.

## Share it with a team

Commit the files `setup` wrote so that your team shares them. The settings
make the marketplace known to a teammate's Claude Code but install nothing.
Each teammate opens the project in Claude Code once and trusts the folder,
which fetches the marketplace, and then runs one of the install commands
above.

## Disable or uninstall

```bash
claude plugin disable banzai@parabolic-plugins
```

To uninstall, give the scope you installed with, `project` or `user`:

```bash
claude plugin uninstall banzai@parabolic-plugins --scope project
```

The documents in your project stay. Version 1 also kept approval records in
`.banzai/` in the project. Nothing reads them any more: you can delete that
directory and its line in `.gitignore`.
