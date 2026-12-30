# decal

A customized copy of Cursor's [pstack](https://github.com/cursor/plugins/tree/main/pstack) (`pstack`), which holds the maintainer's development workflow in `poteto-mode`, plus skills and agents of its own (`decal`), distributed to Claude Code, Codex, Cursor, and OpenCode from one source tree.

`plugins/` and `skills/` are generated from `src/` by `scripts/generate.mjs`; edit `src/`, run `node scripts/generate.mjs`, and commit the result. CI fails when they are stale (`--check`). `src/pstack/` is edited here; the `vendor/pstack` branch holds the untouched upstream copy. To take an upstream update, commit it on that branch and merge the branch.

`poteto-mode` works best with both plugins installed: it uses `ui-verify`, `seiji-diagrams`, and `rex-agents` from `decal`.

## Install

Claude Code:

```
/plugin marketplace add n-seiji/decal
/plugin install decal@n-seiji
/plugin install pstack@n-seiji
```

Codex:

```
codex plugin marketplace add n-seiji/decal
```

Cursor: add this repository as a team marketplace (it reads `.cursor-plugin/marketplace.json`), then install `decal` and `pstack`.

OpenCode (and any other agent supported by the skills CLI), from the generated `skills/`:

```
npx skills add n-seiji/decal -a opencode
```

Installed copies only update when the version changes: `src/manifests/*/decal.json` for `decal`, `src/pstack/.cursor-plugin/plugin.json` for `pstack`.

## Models

Which model does which job differs between machines, so it lives outside this repository. Without the file, every role runs on the model of the chat. Claude Code, Codex, and OpenCode read `~/.config/decal/models.md`; Cursor uses `/setup-pstack`.

```
## Claude Code
feature, refactoring: sonnet
bug-fix: sonnet
review: opus

## Codex
review: inherit-parent
```

The roles are `feature, refactoring`, `bug-fix`, `perf-issue`, `hillclimb`, `judgment and prose`, `review`, `swarm workers`, `arena runners`, `arena cross-judge pool`, and `interrogate reviewers`. The last three take a list.

## Migrating

The Claude Code plugin `everything-coding-agent` is now `decal`: reinstall `decal@n-seiji`, and its skills are `decal:*`. `seiji-workflow-prefs` is now part of `poteto-mode`, and the `ui-verifier` agent is part of the `ui-verify` skill. If you installed `pstack@cursor-plugins` in Claude Code or Codex, uninstall it before installing `pstack@n-seiji`, or each skill appears twice.

## License

MIT. `decal` is derived from affaan-m/everything-claude-code (MIT). `pstack` is by Lauren Tan, MIT (`src/pstack/LICENSE`).
