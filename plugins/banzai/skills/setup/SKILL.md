---
description: Prepare a project for banzai, once per project. Safe to run again.
argument-hint: ""
disable-model-invocation: true
---

# setup

Prepare this project for the banzai plugin. Every step is safe to repeat:
create what is missing, change nothing that is already right, and never
overwrite a file's other content.

The project root is the Git top level, or the working directory when the
project is not in Git. Change no source file.

## Steps

1. `.claude/settings.json`: set `enabledPlugins["banzai@parabolic-plugins"]`
   to `true`. Unless `extraKnownMarketplaces` already has an entry named
   `parabolic-plugins`, add this one, so that a teammate's Claude Code knows
   where the plugin comes from:

   ```json
   "extraKnownMarketplaces": {
     "parabolic-plugins": {
       "source": { "source": "github", "repo": "Parabolic-Technologies/banzai-claude-plugin" }
     }
   }
   ```

   Keep every other key as it is. Create the file when it is missing.
2. `documentation/decisions/README.md`: when the directory has no index yet,
   create this file with the heading `# Decisions` and one line that says
   each decision record is listed here with its status.
3. `documentation/work/.gitkeep`: create it empty when the directory is
   missing or empty, so that Git keeps the directory for the whole team.

A project that an earlier version of the plugin set up may have a `.banzai/`
directory and a line for it in `.gitignore`. Nothing reads them any more: say
in the report that the developer can delete both, and leave them as they are.

## Project facts

The project's facts live in its own instructions file, which the developer
owns: `CLAUDE.md`, or `AGENTS.md` when the project has no `CLAUDE.md`. The
plugin has no template for it. Check that file, and the files it loads, for
the facts a model cannot derive from the code:

- the exact commands to build, test, lint and format;
- conventions the team chose, and constraints;
- a size limit for source and test files;
- the rule for adding a dependency;
- a link to `documentation/decisions/README.md`.

For each missing command, look for it in the project: package scripts, a
Makefile, CI configuration, the README. Then show the developer the exact
lines you would add and ask before you write them. Record only a command you
found in the project or the developer gave you; never guess one. When the
file names no size limit, offer one among those lines: the limit the
project's linter sets on the length of a file, or 500 lines for a source or
test file when it sets none, unless the developer names another number. Do
not describe architecture, modules or data flow; those are read from the
code.

Add the lines to the file that already holds the project's facts, which may
be one that `CLAUDE.md` loads, such as `AGENTS.md`. Never create a
`CLAUDE.md` beside an `AGENTS.md`: by default Claude Code loads `AGENTS.md`
only while the project has no `CLAUDE.md`. When the project has neither
file, create `CLAUDE.md`.

## Secret files

Claude Code can refuse to read a file that a `Read` rule under
`permissions.deny` in `.claude/settings.json` names. Offer such rules for
the project's secret files.

Look for the files by name only, and never open one or search in it: `.env`
files, private keys and files of credentials, at any depth, also those that
Git ignores, and the names of such files in `.gitignore`. Leave out
directories of dependencies and build output. When you find none, offer
nothing here.

Show the developer the exact lines and ask before you write them. Fit them
to what you found; for `.env` files they are:

```json
"permissions": {
  "deny": [
    "Read(**/.env)",
    "Read(**/.env.*)",
    "Read(!**/.env.example)"
  ]
}
```

- Write a path to deny with `**/` in front, so that the rule reaches every
  directory.
- An example file (`.env.example`, `.env.sample`, `.env.template`) stays
  readable: when a rule matches it, a rule with `!` narrows that rule and
  comes after it in the list.
- A file that Git tracks may be one Claude has to read. Name it in the
  question and ask whether it holds a secret. When it does not, let that one
  file through with a `!` rule at the end of the list that gives its path
  from the project root, such as `Read(!/examples/.env)`. Never write
  `Read(!**/.env)`: it makes every `.env` readable.
- Keep every rule that is there, and add yours at the end of the list. Leave
  out a rule when one in the file already covers the same files, also in
  another spelling such as `Read(./.env)` for a file at the root.

Say with the lines what they do not do: a script that opens the file itself
or a `grep -r` over its directory still reads it. Say too that Claude's file
tools can then neither create nor change these files.

## Linter

When the project has no linter (no lint command, no linter configuration
file and no dependency on one), recommend one in the report: a single tool
that is standard for the project's main language and runs with the
toolchain the project already has. Give the command that installs it, a
minimal configuration and the command that runs it.

Where the tool can, that configuration limits the length of a file to the
project's size limit, and the complexity and the length of a function to
the tool's default values. Each limit is an error: one that only warns
does not fail the check, and code grows past it. Test files keep the limit
on a file and have none on the length of a function, because one function
often holds a whole suite. Say that code which already breaks a limit has
to be split, or recorded as an exception, in the work that adds the
linter.

When the project has a linter and its configuration lacks one of these
limits, or sets one as a warning, name what is missing in the report and
show the lines that set it, on the same terms, with one exception: a limit
the configuration already has keeps its value, and only its severity
changes.

A dependency rule says which part of the code may depend on which: a
layer or a module that imports nothing from another, or a part with no
dependency. Look for such rules in the instructions file, the files it
loads and the accepted decision records. A rule whose record names a check
that the project has counts as checked. For each one that no check in the
project fails on, name the rule in the report and show how to check it:
with the project's linter, or the one recommended above, when it can
express the rule, otherwise with a single tool that is standard for the
project's main language. Give the configuration lines, with the rule as an
error, and the command that runs the check, as part of the project's lint
command when the tool is not the linter. Say that code which already
breaks the rule has to be fixed, or recorded as an exception, in the work
that adds the check, so that a new breach fails. When the project states
no such rule, propose none and describe no architecture.

Do not install a tool or change a configuration here: that adds a
dependency or changes source files, which is planned work the developer
starts with `/banzai:feature`.

## Report

List what you created, what you changed and what was already in place. Name
any fact that is still missing from the instructions file. When you offered
rules for secret files and have no answer, show their lines again as not
written. With such rules in place or offered, name Claude Code's `/sandbox`
as an optional extra that holds them for shell commands too, and say that
tests which load `.env` can then fail and that it does not read the `!`
rules. Do not turn it on. Say that the
settings make the marketplace known but install nothing: each teammate opens
the project in Claude Code once, trusts the folder, and then runs
`claude plugin install banzai@parabolic-plugins --scope project`. Then name the
two commands that start work: `/banzai:fix <request>` for a small direct
change and `/banzai:feature <request>` for planned work. Show these in a
`text` code block, not a `bash` one: they go into the message box, and the
shell does not know them. Do not stage or commit.
