---
name: setup-decal
description: Use after installing decal on a machine, when the user wants to set it up or check the setup (「decal をセットアップして」「models.md を作って」), or when poteto-mode or the shared rules do not load in one of the tools. Runs in Claude Code or Codex.
---

# Set up decal

Bring this machine to the state below for every tool it has, then report the state per tool. Run it again at any time: keep what is already right, and never overwrite a file the user wrote without showing the change first.

Find which of `claude`, `codex`, `cursor-agent`, and `opencode` exist, and check each row for those only.

| Tool | Done when |
|---|---|
| Claude Code | `decal@n-seiji` is installed and enabled, and `pstack@n-seiji` is not installed |
| Codex | the same, and the user has trusted decal's `SessionStart` and `SubagentStart` hooks |
| Cursor | Claude Code is done. Cursor loads Claude Code's plugins and their hooks, so a copy of its own would load everything twice |
| OpenCode | `opencode.json` has `~/.claude/plugins/marketplaces/n-seiji/skills` in `skills` and `~/.claude/plugins/marketplaces/n-seiji/src/decal/rules/*.md` in `instructions`, and `~/.config/opencode/commands/poteto-mode.md` links to `~/.claude/plugins/marketplaces/n-seiji/src/opencode/commands/poteto-mode.md`, because OpenCode does not offer skills as slash commands |

- If a config file is a symlink into a dotfiles repository, say so, and change it there through that repository's own process.
- Codex runs a plugin's hook only after the user trusts it, and only the user can: they open `codex`, enter `/hooks`, and approve decal's `SessionStart` and `SubagentStart`. Do not edit the trust records in `config.toml`. Until then the shared rules are missing and only the skills load.
- `~/.codex/AGENTS.md` that starts with `<!-- scripts/codex.sh` is a leftover copy of the shared rules. Offer to delete it once the hooks are trusted. Any other content there belongs to the user.

## Models

`~/.config/decal/models.md` says which model does which job on this machine. It is optional: without it every role runs on the model of the chat.

If it is missing, or lacks a heading for an installed tool, find which models each tool offers here, propose the whole file in one message with a reason per line, and write it when the user agrees. Suggest a cheaper model for writing code, the strongest for review, and `inherit-parent` where you have no reason to choose. Use only names the tool accepts.

```
## Claude Code
feature, refactoring: sonnet
bug-fix: sonnet
perf-issue: sonnet
hillclimb: sonnet
review: opus
swarm workers: inherit-parent

## Codex
review: inherit-parent
```

The other roles are `judgment and prose`, `arena runners`, `arena cross-judge pool`, and `interrogate reviewers`. The last three take a list.

## Prove it

In each tool, start a new non-interactive session in an empty directory and ask, without tools, whether `poteto-mode` is among its skills and what its rules say to read before development work. A missing answer about the rules means the hook or `instructions` is not loading. Report each tool as working, not working with the output, or waiting for the user with the one step left.
