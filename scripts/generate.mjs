#!/usr/bin/env node
// Generates per-tool trees from src/ and the pstack skills that src/pstack.json picks from vendor/pstack.
// A file under src/decal/ replaces the upstream file at the same path. Humans edit src/ only.
//   node scripts/generate.mjs           write plugins/ and skills/
//   node scripts/generate.mjs --check   fail if the committed output is stale
import { chmodSync, existsSync, mkdirSync, readdirSync, readFileSync, rmSync, statSync, writeFileSync } from "node:fs";
import { dirname, join, matchesGlob, posix, relative } from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = join(dirname(fileURLToPath(import.meta.url)), "..");
const SRC = join(ROOT, "src");
const PSTACK = join(ROOT, "vendor/pstack"); // untouched upstream copy, written by update-pstack.mjs
const DECAL = join(SRC, "decal");
const MANAGED = ["plugins", "skills"]; // output roots owned by this script
const readJson = (p) => JSON.parse(readFileSync(p, "utf8"));
const LINK = /\]\(([^)\s]+)\)/g;

function walk(dir) {
  if (!existsSync(dir)) return [];
  return readdirSync(dir).sort().flatMap((name) => {
    if (name === ".DS_Store" || name === "node_modules") return [];
    const path = join(dir, name);
    return statSync(path).isDirectory() ? walk(path) : [path];
  });
}
const entry = (path) => ({ bytes: readFileSync(path), exec: (statSync(path).mode & 0o111) !== 0 });
const skillNames = (dir) => readdirSync(join(dir, "skills")).filter((n) => existsSync(join(dir, "skills", n, "SKILL.md"))).sort();

const PICK = readJson(join(SRC, "pstack.json"));
const upstreamSkills = skillNames(PSTACK);
for (const p of PICK.skills) if (!upstreamSkills.some((n) => matchesGlob(n, p))) throw new Error(`src/pstack.json: no upstream skill matches ${p}`);
const pstackSkills = upstreamSkills.filter((n) => PICK.skills.some((p) => matchesGlob(n, p)));
const allSkills = [...new Set([...pstackSkills, ...skillNames(DECAL)])];

// A tool's vocab: regex rules, and a short note appended to poteto-mode.
function loadVocab(tool) {
  const v = readJson(join(SRC, "vocab", `${tool}.json`));
  const names = [...allSkills].sort((a, b) => b.length - a.length).join("|");
  return {
    notes: readFileSync(join(SRC, "vocab", `${tool}.notes.md`), "utf8"),
    rules: v.rules.map((r) => ({ re: new RegExp(r.pattern.replaceAll("{{skills}}", names), r.flags), replace: r.replace.replaceAll("{{commit}}", PICK.commit) })),
  };
}
// The rules every conversation needs, as the JSON a hook prints to add them to the context.
const rulesText = walk(join(DECAL, "rules")).map((f) => readFileSync(f, "utf8").trim()).join("\n\n");
const rulesHook = (hookEventName) => ({ bytes: Buffer.from(`${JSON.stringify({ hookSpecificOutput: { hookEventName, additionalContext: rulesText } })}\n`), exec: false });
const applyVocab = (vocab, s) => vocab.rules.reduce((acc, r) => acc.replace(r.re, r.replace), s);
const skillOf = (rel) => rel.match(/^skills\/([^/]+)\//)?.[1];

// A relative link that leaves the emitted tree points at the pinned upstream file instead.
function rewriteLinks(s, upstreamRel, emitted) {
  return s.replace(LINK, (link, href) => {
    const target = href.replace(/[#?].*/, "");
    if (!target || /^[a-z][a-z0-9+.-]*:/i.test(target)) return link;
    const path = posix.join(posix.dirname(upstreamRel), target).replace(/\/$/, "");
    if (path.startsWith("..") || emitted.has(path) || [...emitted].some((p) => p.startsWith(`${path}/`))) return link;
    const abs = join(PSTACK, path);
    if (!existsSync(abs)) return link;
    const kind = statSync(abs).isDirectory() ? "tree" : "blob";
    return `](${PICK.upstream}/${kind}/${PICK.commit}/pstack/${path}${href.slice(href.search(/[#?]|$/))})`;
  });
}

// Files under `parts` (skills, agents), keyed by plugin-relative path: the picked pstack files, then decal's on top.
function collect(parts) {
  const out = new Map();
  for (const base of [PSTACK, DECAL]) {
    for (const f of parts.flatMap((part) => walk(join(base, part)))) {
      const rel = relative(base, f).split("\\").join("/");
      const skill = skillOf(rel);
      if (base === DECAL || !skill || pstackSkills.includes(skill)) out.set(rel, f);
    }
  }
  return out;
}

function transform(files, vocab) {
  const emitted = new Set(files.keys());
  const out = new Map();
  for (const [rel, abs] of files) {
    const e = entry(abs);
    if (rel.endsWith(".md")) {
      let s = rewriteLinks(applyVocab(vocab, e.bytes.toString("utf8")), rel, emitted);
      if (rel === "skills/poteto-mode/SKILL.md") s = `${s.trimEnd()}\n${vocab.notes}`;
      e.bytes = Buffer.from(s);
    }
    out.set(rel, e);
  }
  return out;
}

function render() {
  const out = new Map();
  const put = (prefix, files) => { for (const [rel, e] of files) out.set(prefix + rel, e); };

  // Codex does not read a plugin's agents. Cursor has no tree of its own: it loads the plugins Claude Code installed.
  for (const [tool, parts] of [["claude", ["skills", "agents"]], ["codex", ["skills"]]]) {
    const t = transform(collect(parts), loadVocab(tool));
    t.set("LICENSE", entry(join(ROOT, "LICENSE")));
    t.set("LICENSE-pstack", entry(join(PSTACK, "LICENSE")));
    t.set(`.${tool}-plugin/plugin.json`, entry(join(SRC, "manifests", `${tool}.json`)));
    t.set("hooks/hooks.json", entry(join(SRC, "hooks", `${tool}.json`)));
    t.set("hooks/session-start.json", rulesHook("SessionStart"));
    if (tool === "claude") {
      t.set("hooks/subagent-start.json", rulesHook("SubagentStart"));
      t.set("hooks/plan-commit-guard.sh", entry(join(SRC, "hooks/plan-commit-guard.sh")));
    }
    put(`plugins/${tool}/decal/`, t);
  }
  // OpenCode has no plugins, so it reads one flat skills/<name>/.
  put("", transform(collect(["skills"]), loadVocab("opencode")));

  return new Map([...out].sort(([a], [b]) => (a < b ? -1 : a > b ? 1 : 0)));
}

function onDisk() {
  const m = new Map();
  for (const root of MANAGED) for (const f of walk(join(ROOT, root))) m.set(relative(ROOT, f).split("\\").join("/"), entry(f));
  return m;
}

const rendered = render();
if (process.argv.includes("--check")) {
  const have = onDisk();
  const stale = [...new Set([...rendered.keys(), ...have.keys()])].sort().filter((p) => {
    const [w, h] = [rendered.get(p), have.get(p)];
    return !w || !h || !w.bytes.equals(h.bytes) || w.exec !== h.exec;
  });
  if (stale.length > 0) {
    for (const p of stale.slice(0, 50)) console.log(`stale: ${p}`);
    if (stale.length > 50) console.log(`... and ${stale.length - 50} more`);
    console.log("Generated output is out of date. Run `node scripts/generate.mjs` and commit the result.");
    process.exit(1);
  }
  console.log(`Generated output is up to date (${rendered.size} files).`);
} else {
  for (const root of MANAGED) rmSync(join(ROOT, root), { recursive: true, force: true });
  for (const [p, { bytes, exec }] of rendered) {
    const dest = join(ROOT, p);
    mkdirSync(dirname(dest), { recursive: true });
    writeFileSync(dest, bytes);
    chmodSync(dest, exec ? 0o755 : 0o644);
  }
  console.log(`Wrote ${rendered.size} files under ${MANAGED.join(", ")}.`);
}
