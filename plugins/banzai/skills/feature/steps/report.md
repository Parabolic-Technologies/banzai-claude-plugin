# Step: report

`report.md` in the work directory says what was built and how it was
checked. It is started before the first source change, with the approval, and
completed here. It opens with this section:

```markdown
## Approval

Approved <YYYY-MM-DD> by <the output of `git config user.name`>: "<the developer's words, or the option they chose>"

- `<path of the approved file>` <the output of `git hash-object <file>`>
```

Name `plan.md`, `requirements.md` when there is one and each decision record
the plan links to. `git hash-object` works outside a Git project too. When
Git has no name set, leave out `by` and the name. After a new approval,
replace the section's content.

Until the first source change the file holds this section alone, and the
other commands take such a work for approved and not built. The other
sections follow:

1. **Summary**: what was built, in a few sentences.
2. **Tasks**: each task of the plan, done or what is left. Kept up to date
   while the work runs.
3. **Requirements**: each requirement, with the code and the check that
   show it is met, or the gap.
4. **Files**: created, changed and deleted, and `Base: <commit>`, the commit
   the work started from.
5. **Verification**: each command you ran, exactly, with its result. A check
   you did not run is listed as not run, with the reason.
6. **Deviations**: where the result differs from the plan, and why. `None`
   when there are none.
7. **Follow-ups**: what is left for later. `None` when there is nothing.

Update a `CLAUDE.md` or `AGENTS.md` fact only when the work changed a
command, a convention or a constraint.
