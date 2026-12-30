# Limits

What Banzai does not do, and what its approval, its reviews and the deny rules
of `setup` do not hold.

## The approval of a plan

- Nothing technical holds the model to the plan. The commands are
  instructions, and a model can fail to follow them. Look at `git status`
  when it matters that nothing changed yet. When you want a lock, start in
  Claude Code's plan mode, or add a permission rule that asks before `Edit`;
  some cloud sessions [do not apply such rules](install.md#in-the-cloud).
- An approval holds for the exact files you approved. When a commit hook or
  your editor formats Markdown, add `documentation/` to the formatter's ignore
  file: a reformatted plan has to be approved again.
- With no command typed, the plugin does nothing: Claude Code edits your
  files under its own permission rules.
- The plugin approves no tool for itself. Outside auto mode Claude Code can
  ask before a command reads the plugin's own guides, which lie outside your
  project.

## Reviews and checks

- Plan approvals, checks and reviews are no guarantee that a change is
  correct. Read the diff before you commit.

## Secret files

- The deny rules that `setup` offers for secret files are Claude Code's
  [permission rules](https://code.claude.com/docs/en/permissions). They cover
  Claude's file tools and the shell commands it recognizes, such as `cat`. A
  script that opens the file itself, or `grep -r` over its directory, still
  reads it. They apply when you start Claude Code in the directory that holds
  `.claude/settings.json`, not in one below it, and not in every cloud
  session (see [In the cloud](install.md#in-the-cloud)). They do not
  reach Codex.
- Claude Code's sandbox (`/sandbox`) holds those rules for shell commands
  too, so tests that load `.env` can fail in it, and shell commands cannot
  read `.env.example` either. Anthropic says it
  [is not a security boundary](https://code.claude.com/docs/en/sandboxing).

## What is sent to OpenAI

- `/banzai:gpt-review` and `/banzai:review --with-gpt` send the files that
  Codex reads to OpenAI. No other part of the plugin starts Codex.
