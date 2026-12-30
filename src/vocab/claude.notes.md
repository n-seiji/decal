
## Claude Code (generated note)

- `Skill` refuses most pstack skills (`disable-model-invocation: true`). `Read` `skills/<name>/SKILL.md` from this plugin and follow it.
- Bugbot, Cursor Automations, Cursor cloud agents, and a built-in PR tool do not exist here. For a step that needs one, write `Skipped in Claude Code: <step>. <reason>.` in one line and continue. A Bugbot comment on a GitHub PR is an ordinary review thread, and `gh pr create` is not a skip.
- A cloud-agent URL has no counterpart here. Use the session's `.jsonl` or the pushed branch.
- `~/.config/decal/models.md` is optional, differs per machine, and is not loaded for you: read it at the start when it exists, and use the lines under `## Claude Code`. `setup-pstack` is not shipped.
- `scripts/worktree-audit.sh` reads Cursor's transcript folder, so its newest-chat column is empty.
