# Step: report

`report.md` in the work directory says what was built and how it was
checked. It is started before the first source change and completed here:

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
