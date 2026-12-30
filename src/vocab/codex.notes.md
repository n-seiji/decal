
## Codex (generated note)

- Run another pstack skill with `$pstack:<name>`. If it is not in the skills list, `Read` `skills/<name>/SKILL.md` from this plugin and follow it.
- Bugbot, Cursor Automations, Cursor cloud agents, and a built-in PR tool do not exist here. For a step that needs one, write `Skipped in Codex: <step>. <reason>.` in one line and continue. A Bugbot comment on a GitHub PR is an ordinary review thread, and `gh pr create` is not a skip.
- `request_user_input` works only in Plan mode. Elsewhere, and in `codex exec`, ask in plain text or proceed on a stated assumption.
- `poteto-agent` and `comment-sicko` are not distributed as Codex roles. Spawn the default role and put the read instruction in its brief.
- `~/.config/decal/models.md` is optional, differs per machine, and is not loaded for you: read it at the start when it exists, and use the lines under `## Codex`. `setup-pstack` is not shipped.
- `scripts/worktree-audit.sh` reads Cursor's transcript folder, so its newest-chat column is empty.
