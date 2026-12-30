# decal

Skills and agents for the maintainer's development workflow (`decal`), plus Cursor's [pstack](https://github.com/cursor/plugins/tree/main/pstack) (`pstack`), distributed to Claude Code, Codex, Cursor, and OpenCode from one source tree.

`plugins/` and `skills/` are generated from `src/` by `scripts/generate.mjs`; edit `src/`, run `node scripts/generate.mjs`, and commit the result. CI fails when they are stale (`--check`). `src/pstack/` is a verbatim copy of upstream; do not edit it.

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

`ui-verifier` needs the Claude in Chrome extension. Installed copies only update when `version` in `src/manifests/*/<plugin>.json` changes.

## Migrating

The Claude Code plugin `everything-coding-agent` is now `decal`: reinstall `decal@n-seiji`, and its skills are `decal:*`. If you installed `pstack@cursor-plugins` in Claude Code or Codex, uninstall it before installing `pstack@n-seiji`, or each skill appears twice.

## License

MIT. `decal` is derived from affaan-m/everything-claude-code (MIT). `pstack` is by Lauren Tan, MIT (`src/pstack/LICENSE`).
