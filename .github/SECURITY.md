# Security Policy

## Reporting a vulnerability

Email [alexander@parabolic.io](mailto:alexander@parabolic.io) with the subject
`Banzai security report`. Please report suspected vulnerabilities privately
before opening a public issue or pull request containing exploit details.

Include the affected Banzai version or commit, the operating system, the
Claude Code version, a minimal reproduction, expected and
observed behavior, and the potential impact. Use a disposable repository and
synthetic data where possible. Do not send credentials, customer data, private
source code, or complete model transcripts. Start with a redacted description
if the reproduction itself is sensitive.

The maintainer will assess reproducibility and impact and coordinate a fix and
disclosure when appropriate. This project does not promise a response
deadline, patch date, bug bounty, or long-term support period.

## Version scope

The first release of this plugin is **1.0.0**. Security fixes target the
latest release; older releases have no promised backport support. If
you find a problem on an older version, include that version in your report.

## What the plan approval is, and is not

The commands tell the model to change no source file before the developer
approved the plan. That is an instruction. The plugin has no hook and no
sandbox, and nothing technical stops a model that does not follow it. A
source change before the approval is an ordinary bug: use the public issue
tracker. The known limits are listed in the [README](../README.md#limits).

Please do report, privately:

- a way for the plugin to have Claude run code, write outside the project or
  disclose data that its documentation does not describe;
- a way for text in a project's files to have a command do so.

## Execution and data boundaries

The plugin runs no code of its own and makes no network request. Its commands
have Claude Code write files, run the project's checks and Git, under Claude
Code's own permissions. `/banzai:gpt-review` and `/banzai:review --with-gpt`
start OpenAI's Codex CLI, which sends what it reads to OpenAI.

Claude Code is a separate client. Review its permissions and configuration
before you run it on an untrusted repository. Project material that it sends
to its provider is subject to its configuration and that provider's terms.

Do not test against other people's repositories, accounts, or systems without
authorization. For ordinary bugs and questions, use the
[public issue tracker](https://github.com/Parabolic-Technologies/banzai-claude-plugin/issues).
