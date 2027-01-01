---
name: setup-decal
description: Use after installing decal on a machine, when the user wants to set it up or check the setup (「decal をセットアップして」「models.md を作って」), or when poteto-mode does not load in one of the tools. Runs in Claude Code or Codex.
---

# Set up decal

Bring this machine to the state below for every tool it has, then report the state per tool. Run it again at any time: keep what is already right, and never overwrite a file the user wrote without showing the change first.

Find which of `claude`, `codex`, `cursor-agent`, and `opencode` exist, and check each row for those only.

| Tool | Done when |
|---|---|
| Claude Code | `decal@n-seiji` is installed and enabled, and `pstack@n-seiji` is not installed |
| Codex | the same |
| Cursor | Claude Code is done. Cursor loads Claude Code's plugins, so a copy of its own would load everything twice |
| OpenCode | `opencode.json` has `~/.claude/plugins/marketplaces/n-seiji/skills` in `skills`, and `~/.config/opencode/commands/poteto-mode.md` links to `~/.claude/plugins/marketplaces/n-seiji/src/opencode/commands/poteto-mode.md`, because OpenCode does not offer skills as slash commands |

- If a config file is a symlink into a dotfiles repository, say so, and change it there through that repository's own process.
- Shared rules from decal 9.3 and earlier now live in `poteto-mode`. Offer to remove what is left of them: `~/.codex/AGENTS.md` if it starts with `<!-- scripts/codex.sh`, and `src/decal/rules/*.md` in `instructions` of `opencode.json`. Any other content there belongs to the user.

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

On a machine with Rex, a `## Rex` heading can also change who **rex-agents** brings in. Add it only when the user wants this machine to differ from that skill's defaults, for example where Codex must not see the code:

```
## Rex
review: alone
design: alone
stuck: alone
tool: alone
handover: alone
split: alone
```

Each line takes `other`, `claude`, `codex`, or `alone`.

## Prove it

In each tool, start a new non-interactive session in an empty directory and ask, without tools, whether `poteto-mode` is among its skills. Report each tool as working, not working with the output, or waiting for the user with the one step left.
