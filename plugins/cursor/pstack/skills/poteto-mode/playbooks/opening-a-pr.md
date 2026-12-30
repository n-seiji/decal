### Opening a PR

Invoked at the end of every other playbook.

1. **Review first.** An agent that did not write the change reviews the whole branch diff against the goal. Fix what it proves, then run the repository's checks. Look through the list of added files for anything the task did not ask for.
2. **Draft or ready.** Open it ready when that review and the checks have passed. Otherwise open a draft, say what is missing, and mark it ready (`gh pr ready`) once both have passed. Set the base explicitly, and stack follow-ups by base branch.
3. **Title:** `type(scope): subject`, naming a real symbol when one carries the change.
4. **Body.** Write it in the user's language for a reader who does not know the history. Describe the whole branch as if the current design had been the plan from the start. Use the repository's template when there is one, and add what it lacks:
   - A summary of a few lines: what it does and why it is needed.
   - A diagram, always. A small change gets a small one. Draw it per the **seiji-diagrams** skill (decal plugin).
   - What it affects, and anything in the diff beyond the stated purpose.
   - Rejected alternatives a reviewer would otherwise ask about.
   - Verification: how to operate it and what counts as OK, per case, with done and not done kept apart.
5. **Evidence, in the body.** For UI, screenshots of the checked states, before and after when something changed (**ui-verify** covers attaching them). For an API or a CLI, the command you ran and the response, trimmed. For a measurement, the numbers. Remove tokens, cookies, and personal data first. Long logs go in a `<details>` block or a comment.
6. **Issue link.** `Closes #N`, or `Part of #N` when work remains. GitHub does not link the second one, so add the PR to the issue's Development panel, or say in the report that it still has to be added.
7. Rewrite the body, the diagram, and the evidence whenever the PR changes. Then watch CI to its result.

Opening a PR does not start a babysit, and a green PR is not permission to merge.
