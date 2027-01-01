# decal

The maintainer's development workflow, distributed as one plugin to Claude Code, Codex, Cursor, and OpenCode. It is based on Cursor's [pstack](https://github.com/cursor/plugins/tree/main/pstack): `poteto-mode` is customized, the pstack skills it uses ship as they are, and the rest (`ui-verify`, `seiji-diagrams`, `decision-page`, `rex-agents`, `tune-poteto-mode`, and others) is written here.

- `vendor/pstack/`: the untouched upstream copy. It is not distributed, and never edited.
- `src/pstack.json`: which upstream skills ship.
- `src/decal/`: this repository's own skills. A file here replaces the upstream file at the same path, which is how `poteto-mode` is customized.
- `plugins/` and `skills/`: generated. Run `node scripts/generate.mjs` and commit the result. CI fails when they are stale.

To take an upstream update, run `node scripts/update-pstack.mjs`. It replaces `vendor/pstack/` and lists the changed files that `src/decal/` replaces, which are the ones to carry over by hand.

Installed copies only update when the version in `src/manifests/*.json` changes.

## Install

Claude Code:

```
/plugin marketplace add n-seiji/decal
/plugin install decal@n-seiji
```

Codex:

```
codex plugin marketplace add n-seiji/decal
codex plugin add decal@n-seiji
```

Cursor loads the plugins that Claude Code has installed, so it needs no step of its own.

OpenCode reads the generated `skills/`. Add its path in a clone to `skills` in `opencode.json`.

Then ask the agent in Claude Code or Codex to run `setup-decal`. It checks every tool on the machine and creates the models file.

## Models

Which model does which job differs between machines, so it lives outside this repository. Without the file, every role runs on the model of the chat. Every tool reads its own heading in `~/.config/decal/models.md`. An optional `## Rex` heading there changes when `rex-agents` brings in Claude or Codex on that machine.

```
## Claude Code
feature, refactoring: sonnet
bug-fix: sonnet
review: opus
swarm workers: inherit-parent

## Codex
review: inherit-parent
```

The roles are `feature, refactoring`, `bug-fix`, `perf-issue`, `hillclimb`, `judgment and prose`, `review`, `swarm workers`, `arena runners`, `arena cross-judge pool`, and `interrogate reviewers`. The last three take a list.

## Migrating

From 9.3 and earlier: nothing is added to every conversation any more. The shared rules are part of `poteto-mode`. Remove `src/decal/rules/*.md` from `instructions` in `opencode.json`, and any copies of the rules in `~/.claude/rules/`, `~/.codex/AGENTS.md`, and `~/.cursor/hooks.json`.

From 8.x: the `pstack` plugin is gone and its skills are now `decal:*`. Update `decal`, then run `claude plugin uninstall pstack@n-seiji` and `codex plugin remove pstack@n-seiji`; Codex keeps loading the old copy until you do. In Cursor, uninstall both plugins if you added this repository as a marketplace, and move the model choices from `~/.cursor/rules/pstack-models.mdc` to `## Cursor` in `~/.config/decal/models.md`.

## License

MIT. `decal` is derived from affaan-m/everything-claude-code (MIT). pstack is by Lauren Tan, MIT (`vendor/pstack/LICENSE`). `ui-verify/slop.md` is adapted from [unslop](https://github.com/heydamir/unslop) by Damir Sokolovsky, CC BY 4.0.
