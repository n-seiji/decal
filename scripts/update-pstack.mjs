#!/usr/bin/env node
// Replaces vendor/pstack with upstream and reports what needs a look. Review the diff before committing.
//   node scripts/update-pstack.mjs [ref]
import { execFileSync } from "node:child_process";
import { cpSync, existsSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = join(dirname(fileURLToPath(import.meta.url)), "..");
const PICK = join(ROOT, "src/pstack.json");
const VENDOR = "vendor/pstack";
const pick = JSON.parse(readFileSync(PICK, "utf8"));
const git = (cwd, ...args) => execFileSync("git", args, { cwd, encoding: "utf8" }).trim();

if (git(ROOT, "status", "--porcelain", "--", VENDOR)) throw new Error(`${VENDOR} has uncommitted changes`);

const tmp = mkdtempSync(join(tmpdir(), "pstack-"));
try {
  git(tmp, "init", "-q");
  git(tmp, "fetch", "-q", "--depth=1", pick.upstream, process.argv[2] ?? "HEAD");
  git(tmp, "checkout", "-q", "FETCH_HEAD", "--", "pstack");
  rmSync(join(ROOT, VENDOR), { recursive: true, force: true });
  cpSync(join(tmp, "pstack"), join(ROOT, VENDOR), { recursive: true, verbatimSymlinks: true });
  writeFileSync(PICK, `${JSON.stringify({ ...pick, commit: git(tmp, "rev-parse", "FETCH_HEAD") }, null, 2)}\n`);
} finally {
  rmSync(tmp, { recursive: true, force: true });
}

git(ROOT, "add", "-N", "-f", "--", VENDOR); // -f: the root .gitignore must not drop upstream files
const changed = git(ROOT, "diff", "HEAD", "--no-renames", "--name-status", "--", VENDOR).split("\n").filter(Boolean).map((l) => l.split("\t"));
const rel = (path) => path.slice(VENDOR.length + 1);
const list = (title, items) => console.log(`\n${title}\n${items.map((i) => `  ${i}`).join("\n") || "  none"}`);

console.log(`${changed.length} upstream files changed.`);
list("Replaced by src/decal, so carry over what you want by hand:", changed.filter(([, p]) => existsSync(join(ROOT, "src/decal", rel(p)))).map(([s, p]) => `${s} ${p}`));
list("New skills, shipped only if src/pstack.json lists them:", changed.filter(([s, p]) => s === "A" && /^skills\/[^/]+\/SKILL\.md$/.test(rel(p))).map(([, p]) => p));
console.log("\nNext: review `git diff HEAD vendor/pstack`, run `node scripts/generate.mjs`, and raise the version in src/manifests/.");
