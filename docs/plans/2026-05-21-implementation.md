# open-nous-dev-plugin — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Extract 5 high-value gstack skills into a clean personal Claude Code plugin at `github.com/LAVOZDELINFIERNO/open-nous-dev-plugin`, then thoroughly uninstall gstack and clean every trace it left.

**Architecture:** Standard Claude Code plugin layout (`.claude-plugin/plugin.json` + `marketplace.json` + `skills/<name>/SKILL.md`). Zero runtime code, zero infrastructure. Each SKILL.md is the gstack original with preamble stripped, gstack-specific frontmatter fields removed, and a bilingual (zh/en) description with Chinese voice triggers added.

**Tech Stack:** bash, awk, git, gh CLI, GitHub. No build step, no package manager, no runtime deps.

**Reference:** `docs/specs/2026-05-21-design.md` (this repo) — the design this plan implements.

---

## File Structure (what we will create / modify / delete)

### Will create under `~/Project/open-nous-dev-plugin/`
- `.claude-plugin/plugin.json` — plugin manifest
- `.claude-plugin/marketplace.json` — self-hosted marketplace pointing at this repo
- `skills/office-hours/SKILL.md` — cleaned copy
- `skills/plan-ceo-review/SKILL.md` — cleaned copy
- `skills/plan-eng-review/SKILL.md` — cleaned copy
- `skills/plan-design-review/SKILL.md` — cleaned copy
- `skills/ship/SKILL.md` — cleaned copy
- `README.md`
- `CHANGELOG.md`
- `LICENSE` (MIT)
- `.gitignore`
- `scripts/strip-preamble.sh` — awk helper that prints SKILL.md without gstack preamble

### Will modify
- `~/.claude/settings.json` — add `extraKnownMarketplaces.open-nous` entry
- `~/.claude/CLAUDE.md` — delete all 41 lines (entire file is gstack content)
- `~/Project/legalsuite/CLAUDE.md` — delete lines 257-270 (gstack section), edit lines 271-288 (codex/routing sections) to remove gstack mentions
- `~/Project/legalsuite/.claude/settings.local.json` — remove 13 gstack-path permission entries
- `~/Project/rainmaker/.claude/worktrees/docs-dev-guide-and-pmbt-ref/.gitignore` — drop `.gstack/` line
- `~/Project/rainmaker/.claude/worktrees/docs-dev-guide-and-pmbt-ref/AGENT.md` — drop gstack mention
- `~/Project/rainmaker/.claude/worktrees/nt-1227-upgrade/.gitignore` — drop `.gstack/` line
- `~/Project/rainmaker/.claude/worktrees/nt-1227-upgrade/AGENT.md` — drop gstack mention

### Will delete
- `~/.claude/skills/{office-hours,plan-ceo-review,plan-eng-review,plan-design-review,ship,…}` and 35 more — all 40 gstack wrapper symlink dirs
- `~/.claude/skills/gstack/` — main gstack repo (1.4 GB)
- `~/.gstack/` — gstack user-data dir (~13 MB)

---

## Phase A — Build the Plugin (gstack untouched)

### Task A1: Initialize plugin repo skeleton

**Files:**
- Create: `~/Project/open-nous-dev-plugin/.gitignore`
- Create: `~/Project/open-nous-dev-plugin/LICENSE`
- Create: `~/Project/open-nous-dev-plugin/README.md`
- Create: `~/Project/open-nous-dev-plugin/CHANGELOG.md`
- Create: `~/Project/open-nous-dev-plugin/.claude-plugin/plugin.json`
- Create: `~/Project/open-nous-dev-plugin/.claude-plugin/marketplace.json`

The repo working dir + `docs/specs/` and `docs/plans/` already exist (spec and this plan are already there).

- [ ] **Step 1: Confirm working dir exists and is clean**

Run:
```bash
cd ~/Project/open-nous-dev-plugin
ls -la
```
Expected: shows `docs/` (with `specs/` and `plans/`), nothing else. No `.git/` yet.

- [ ] **Step 2: Write `.gitignore`**

File: `~/Project/open-nous-dev-plugin/.gitignore`
```gitignore
.DS_Store
*.log
node_modules/
.tmp/
```

- [ ] **Step 3: Write `LICENSE` (MIT)**

File: `~/Project/open-nous-dev-plugin/LICENSE`
```
MIT License

Copyright (c) 2026 cuimingjun (LAVOZDELINFIERNO)

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

- [ ] **Step 4: Write `README.md`**

File: `~/Project/open-nous-dev-plugin/README.md`
```markdown
# open-nous-dev-plugin

Personal Claude Code plugin — 5 high-signal dev workflow skills, no infrastructure.

## Skills

| Slash command | 中文别名 | Purpose |
|---|---|---|
| `/office-hours` | 构思、早期评估 | YC Office Hours — six forcing questions + builder-mode brainstorming. Saves a design doc. |
| `/plan-ceo-review` | 老板视角、野心检验 | CEO-mode plan review — rethink scope, find the 10× product. |
| `/plan-eng-review` | 工程评审、架构锁定 | Eng manager-mode plan review — lock architecture, data flow, edge cases, tests. |
| `/plan-design-review` | 设计评审 | Designer's eye plan review — score each dimension 0-10, fix the plan. |
| `/ship` | 发版、发布、上线 | Ship workflow — tests, version bump, CHANGELOG, commit, push, PR. |

## Install

Add the marketplace to `~/.claude/settings.json`:

```json
{
  "extraKnownMarketplaces": {
    "open-nous": {
      "source": { "source": "github", "repo": "LAVOZDELINFIERNO/open-nous-dev-plugin" },
      "autoUpdate": true
    }
  }
}
```

Then inside Claude Code:

```
/plugin install open-nous-dev-plugin@open-nous
```

## Local development

```bash
git clone git@github.com:LAVOZDELINFIERNO/open-nous-dev-plugin.git ~/Project/open-nous-dev-plugin
cd ~/Project/open-nous-dev-plugin
# edit skills/<name>/SKILL.md, commit, push
```

## Origin

These 5 skills are cleaned/extracted from [garrytan/gstack](https://github.com/garrytan/gstack)'s
v0.17.0.0 (commit `23000672`). All gstack-specific infrastructure (telemetry, update checks,
session tracking, learnings store, voice-trigger registration) has been removed; only the
prompt content remains. See `docs/specs/2026-05-21-design.md` for the design rationale.

## License

MIT — see `LICENSE`.
```

- [ ] **Step 5: Write `CHANGELOG.md`**

File: `~/Project/open-nous-dev-plugin/CHANGELOG.md`
```markdown
# Changelog

## v0.1.0 — 2026-05-21

- Initial release.
- 5 skills extracted from gstack v0.17.0.0: `office-hours`, `plan-ceo-review`,
  `plan-eng-review`, `plan-design-review`, `ship`.
- All gstack infrastructure (telemetry, update-check, learnings, timeline,
  session-tracking) stripped from preamble.
- Frontmatter cleaned of gstack-specific fields (`preamble-tier`, `benefits-from`,
  `(gstack)` markers).
- Bilingual (zh/en) descriptions and Chinese voice triggers added.
```

- [ ] **Step 6: Create `.claude-plugin/` directory and `plugin.json`**

File: `~/Project/open-nous-dev-plugin/.claude-plugin/plugin.json`
```json
{
  "name": "open-nous-dev-plugin",
  "version": "0.1.0",
  "description": "Personal dev workflow skills: office-hours, multi-angle plan review, ship PR.",
  "author": "LAVOZDELINFIERNO",
  "homepage": "https://github.com/LAVOZDELINFIERNO/open-nous-dev-plugin",
  "license": "MIT"
}
```

- [ ] **Step 7: Write `.claude-plugin/marketplace.json`**

File: `~/Project/open-nous-dev-plugin/.claude-plugin/marketplace.json`
```json
{
  "name": "open-nous",
  "owner": {
    "name": "LAVOZDELINFIERNO",
    "url": "https://github.com/LAVOZDELINFIERNO"
  },
  "plugins": [
    {
      "name": "open-nous-dev-plugin",
      "source": ".",
      "description": "Personal dev workflow skills",
      "version": "0.1.0"
    }
  ]
}
```

- [ ] **Step 8: `git init` + first commit**

Run:
```bash
cd ~/Project/open-nous-dev-plugin
git init -b main
git add .gitignore LICENSE README.md CHANGELOG.md .claude-plugin/ docs/
git status
```
Expected: shows the files staged on branch `main`.

```bash
git commit -m "chore: initialize open-nous-dev-plugin scaffold"
```
Expected: commit succeeds.

---

### Task A2: Write the preamble-stripping helper

**Files:**
- Create: `~/Project/open-nous-dev-plugin/scripts/strip-preamble.sh`

Each gstack SKILL.md has this shape:
```
---
<frontmatter>
---
<!-- AUTO-GENERATED ... -->
<!-- Regenerate: bun run gen:skill-docs -->

## Preamble (run first)

```bash
<gstack infrastructure bash — DELETE>
```

(maybe blank line)

```bash
<second gstack bash block — DELETE>
```

## <first real section title>
<real prompt content — KEEP>
```

The strip script outputs everything BEFORE the first `<!-- AUTO-GENERATED` line, then everything AFTER the second `\`\`\`` (closing fence) of the preamble.

- [ ] **Step 1: Create the script file**

File: `~/Project/open-nous-dev-plugin/scripts/strip-preamble.sh`
```bash
#!/usr/bin/env bash
# Reads a gstack SKILL.md on stdin, prints the same file with the gstack preamble removed.
# Strategy: pass through everything up to (but not including) the line
# starting with "<!-- AUTO-GENERATED", then skip until two ```bash...``` blocks
# (the gstack preamble) have been consumed, then pass through the rest.

set -euo pipefail

awk '
  BEGIN { phase = "pre"; fences = 0 }
  phase == "pre" {
    if ($0 ~ /^<!-- AUTO-GENERATED/) { phase = "skip"; next }
    print; next
  }
  phase == "skip" {
    if ($0 ~ /^```$/ || $0 ~ /^```bash$/ || $0 ~ /^```sh$/) {
      fences++
      if (fences == 4) { phase = "post" }   # 2 fences open + 2 close = 4
      next
    }
    next
  }
  phase == "post" { print }
'
```

- [ ] **Step 2: Make the script executable**

Run:
```bash
chmod +x ~/Project/open-nous-dev-plugin/scripts/strip-preamble.sh
ls -la ~/Project/open-nous-dev-plugin/scripts/strip-preamble.sh
```
Expected: file shows `-rwxr-xr-x`.

- [ ] **Step 3: Dry-run the script on office-hours and inspect**

Run:
```bash
~/Project/open-nous-dev-plugin/scripts/strip-preamble.sh < ~/.claude/skills/gstack/office-hours/SKILL.md | head -30
```
Expected: prints the YAML frontmatter (lines 1-26 of original), then the first real
section title (e.g. `## When this skill triggers` or similar) — no AUTO-GENERATED line,
no `## Preamble (run first)`, no `\`\`\`bash` block.

- [ ] **Step 4: Verify line count is sensible**

Run:
```bash
ORIG=$(wc -l < ~/.claude/skills/gstack/office-hours/SKILL.md)
STRIPPED=$(~/Project/open-nous-dev-plugin/scripts/strip-preamble.sh < ~/.claude/skills/gstack/office-hours/SKILL.md | wc -l)
echo "orig=$ORIG stripped=$STRIPPED diff=$((ORIG - STRIPPED))"
```
Expected: `diff` ≈ 100 (office-hours preamble spans lines 27-127, so ~100 lines should be removed).

- [ ] **Step 5: Commit the script**

Run:
```bash
cd ~/Project/open-nous-dev-plugin
git add scripts/strip-preamble.sh
git commit -m "tools: add preamble-stripping awk helper"
```
Expected: commit succeeds.

---

### Task A3: Build `skills/office-hours/SKILL.md`

**Files:**
- Create: `~/Project/open-nous-dev-plugin/skills/office-hours/SKILL.md`

Process: pipe the gstack original through `strip-preamble.sh`, then manually overwrite the YAML frontmatter (top of file between the two `---` lines) with the new bilingual version.

- [ ] **Step 1: Generate the stripped file as a baseline**

Run:
```bash
mkdir -p ~/Project/open-nous-dev-plugin/skills/office-hours
~/Project/open-nous-dev-plugin/scripts/strip-preamble.sh < ~/.claude/skills/gstack/office-hours/SKILL.md > ~/Project/open-nous-dev-plugin/skills/office-hours/SKILL.md
wc -l ~/Project/open-nous-dev-plugin/skills/office-hours/SKILL.md
```
Expected: ~1700 lines (orig 1825 minus ~100 preamble).

- [ ] **Step 2: Replace the frontmatter block at top of file**

The current top of `~/Project/open-nous-dev-plugin/skills/office-hours/SKILL.md` is the gstack frontmatter (between two `---` lines). Replace the entire block with this exact content:

```yaml
---
name: office-hours
description: |
  YC Office Hours——两种模式。Startup 模式：六个直击需求、现状、产品定位的发问；
  Builder 模式：side project / hackathon / 学习 / 开源的设计思考构思。生成 design doc。
  YC Office Hours — two modes. Startup mode: six forcing questions on demand,
  status quo, specificity, wedge, observation, future-fit. Builder mode: design
  thinking brainstorming for side projects, hackathons, learning, open source.
  Saves a design doc.
  触发关键词：构思、早期评估、想法验证、要不要做、office hours, brainstorm this,
  I have an idea, is this worth building, help me think through this.
  Use before /plan-ceo-review or /plan-eng-review on new ideas/products.
allowed-tools:
  - Bash
  - Read
  - Grep
  - Glob
  - Write
  - Edit
  - AskUserQuestion
  - WebSearch
---
```

Use the `Edit` tool with `old_string` set to the existing gstack frontmatter (the block starting `---\nname: office-hours` and ending at the next `---` line) and `new_string` set to the YAML above.

- [ ] **Step 3: Sanity-check the result**

Run:
```bash
head -25 ~/Project/open-nous-dev-plugin/skills/office-hours/SKILL.md
```
Expected: new frontmatter visible, no `preamble-tier`, no `benefits-from`, no `version`, no `(gstack)` marker. `allowed-tools` list preserved.

Run:
```bash
grep -nE '~/.gstack|gstack-config|gstack-telemetry|gstack-update-check|gstack-timeline|~/.claude/skills/gstack' ~/Project/open-nous-dev-plugin/skills/office-hours/SKILL.md || echo "OK: no infrastructure refs"
```
Expected: prints `OK: no infrastructure refs` (the body shouldn't reference any gstack internals — they were all in the preamble we stripped).

- [ ] **Step 4: Commit**

Run:
```bash
cd ~/Project/open-nous-dev-plugin
git add skills/office-hours/SKILL.md
git commit -m "feat(skills): add office-hours skill (cleaned from gstack)"
```
Expected: commit succeeds.

---

### Task A4: Build `skills/plan-ceo-review/SKILL.md`

**Files:**
- Create: `~/Project/open-nous-dev-plugin/skills/plan-ceo-review/SKILL.md`

- [ ] **Step 1: Generate stripped baseline**

Run:
```bash
mkdir -p ~/Project/open-nous-dev-plugin/skills/plan-ceo-review
~/Project/open-nous-dev-plugin/scripts/strip-preamble.sh < ~/.claude/skills/gstack/plan-ceo-review/SKILL.md > ~/Project/open-nous-dev-plugin/skills/plan-ceo-review/SKILL.md
wc -l ~/Project/open-nous-dev-plugin/skills/plan-ceo-review/SKILL.md
```
Expected: ~1720 lines.

- [ ] **Step 2: Replace the frontmatter block**

Replace the entire frontmatter (between the two `---` lines at the top) with:

```yaml
---
name: plan-ceo-review
description: |
  CEO / 创始人视角 plan review——重新思考问题、追求 10 星产品、挑战前提、
  在能带来更好产品时主动扩张范围。四种模式：SCOPE EXPANSION（敢大）、
  SELECTIVE EXPANSION（守范围 + 精选扩张）、HOLD SCOPE（最严格执行）、SCOPE REDUCTION（剥到本质）。
  CEO/founder-mode plan review. Rethink the problem, find the 10-star product,
  challenge premises, expand scope when it creates a better product.
  Four modes: SCOPE EXPANSION, SELECTIVE EXPANSION, HOLD SCOPE, SCOPE REDUCTION.
  触发关键词：老板视角、野心检验、想得更大、CEO 视角、ceo review, think bigger,
  expand scope, strategy review, rethink this.
  Use when questioning ambition/scope of a plan, before locking it down.
allowed-tools:
  - Read
  - Grep
  - Glob
  - Bash
  - AskUserQuestion
  - WebSearch
---
```

Use the `Edit` tool.

- [ ] **Step 3: Sanity-check**

Run:
```bash
head -22 ~/Project/open-nous-dev-plugin/skills/plan-ceo-review/SKILL.md
grep -nE '~/.gstack|gstack-config|gstack-telemetry|gstack-update-check|gstack-timeline|~/.claude/skills/gstack' ~/Project/open-nous-dev-plugin/skills/plan-ceo-review/SKILL.md || echo "OK: no infrastructure refs"
```
Expected: new frontmatter; `OK: no infrastructure refs`.

Note: the body of this skill references `/office-hours` 4-5 times (which is fine — `/office-hours` is also in this plugin). Do not modify those references.

- [ ] **Step 4: Commit**

Run:
```bash
cd ~/Project/open-nous-dev-plugin
git add skills/plan-ceo-review/SKILL.md
git commit -m "feat(skills): add plan-ceo-review skill (cleaned from gstack)"
```

---

### Task A5: Build `skills/plan-eng-review/SKILL.md`

**Files:**
- Create: `~/Project/open-nous-dev-plugin/skills/plan-eng-review/SKILL.md`

- [ ] **Step 1: Generate stripped baseline**

Run:
```bash
mkdir -p ~/Project/open-nous-dev-plugin/skills/plan-eng-review
~/Project/open-nous-dev-plugin/scripts/strip-preamble.sh < ~/.claude/skills/gstack/plan-eng-review/SKILL.md > ~/Project/open-nous-dev-plugin/skills/plan-eng-review/SKILL.md
wc -l ~/Project/open-nous-dev-plugin/skills/plan-eng-review/SKILL.md
```
Expected: ~1310 lines.

- [ ] **Step 2: Replace the frontmatter block**

Replace the frontmatter with:

```yaml
---
name: plan-eng-review
description: |
  Eng manager 视角 plan review——锁架构、数据流、图表、边界情况、测试覆盖、性能。
  交互式逐项给出有立场的建议。
  Eng manager-mode plan review. Lock in execution plan — architecture, data flow,
  diagrams, edge cases, test coverage, performance. Walks through issues interactively.
  触发关键词：工程评审、架构锁定、技术评审、tech review, technical review,
  lock the plan, eng review, review the architecture.
  Use after a plan is drafted, before implementation starts.
allowed-tools:
  - Read
  - Write
  - Grep
  - Glob
  - AskUserQuestion
  - Bash
  - WebSearch
---
```

Use the `Edit` tool.

- [ ] **Step 3: Sanity-check**

Run:
```bash
head -20 ~/Project/open-nous-dev-plugin/skills/plan-eng-review/SKILL.md
grep -nE '~/.gstack|gstack-config|gstack-telemetry|gstack-update-check|gstack-timeline|~/.claude/skills/gstack' ~/Project/open-nous-dev-plugin/skills/plan-eng-review/SKILL.md || echo "OK: no infrastructure refs"
```

- [ ] **Step 4: Commit**

Run:
```bash
cd ~/Project/open-nous-dev-plugin
git add skills/plan-eng-review/SKILL.md
git commit -m "feat(skills): add plan-eng-review skill (cleaned from gstack)"
```

---

### Task A6: Build `skills/plan-design-review/SKILL.md`

**Files:**
- Create: `~/Project/open-nous-dev-plugin/skills/plan-design-review/SKILL.md`

- [ ] **Step 1: Generate stripped baseline**

Run:
```bash
mkdir -p ~/Project/open-nous-dev-plugin/skills/plan-design-review
~/Project/open-nous-dev-plugin/scripts/strip-preamble.sh < ~/.claude/skills/gstack/plan-design-review/SKILL.md > ~/Project/open-nous-dev-plugin/skills/plan-design-review/SKILL.md
wc -l ~/Project/open-nous-dev-plugin/skills/plan-design-review/SKILL.md
```
Expected: ~1500 lines.

- [ ] **Step 2: Replace the frontmatter block**

Replace the frontmatter with:

```yaml
---
name: plan-design-review
description: |
  设计师视角 plan review——逐维度 0-10 打分、说明什么样能成 10 分、然后改进 plan 达成。
  Plan mode 适用；现场视觉审计请用单独工具。
  Designer's eye plan review — interactive scoring per design dimension 0-10,
  explains what would make it a 10, then fixes the plan. Works in plan mode.
  For live site visual audits use a dedicated review tool.
  触发关键词：设计评审、视觉评审、UI 评审、design review, design critique, plan design review.
  Use when a plan involves UI/UX, before implementation.
allowed-tools:
  - Read
  - Edit
  - Grep
  - Glob
  - Bash
  - AskUserQuestion
---
```

Use the `Edit` tool.

- [ ] **Step 3: Sanity-check**

Run:
```bash
head -18 ~/Project/open-nous-dev-plugin/skills/plan-design-review/SKILL.md
grep -nE '~/.gstack|gstack-config|gstack-telemetry|gstack-update-check|gstack-timeline|~/.claude/skills/gstack' ~/Project/open-nous-dev-plugin/skills/plan-design-review/SKILL.md || echo "OK: no infrastructure refs"
```

- [ ] **Step 4: Commit**

Run:
```bash
cd ~/Project/open-nous-dev-plugin
git add skills/plan-design-review/SKILL.md
git commit -m "feat(skills): add plan-design-review skill (cleaned from gstack)"
```

---

### Task A7: Build `skills/ship/SKILL.md`

**Files:**
- Create: `~/Project/open-nous-dev-plugin/skills/ship/SKILL.md`

- [ ] **Step 1: Generate stripped baseline**

Run:
```bash
mkdir -p ~/Project/open-nous-dev-plugin/skills/ship
~/Project/open-nous-dev-plugin/scripts/strip-preamble.sh < ~/.claude/skills/gstack/ship/SKILL.md > ~/Project/open-nous-dev-plugin/skills/ship/SKILL.md
wc -l ~/Project/open-nous-dev-plugin/skills/ship/SKILL.md
```
Expected: ~2420 lines.

- [ ] **Step 2: Replace the frontmatter block**

Replace the frontmatter with:

```yaml
---
name: ship
description: |
  Ship 工作流：合 base 分支、跑测试、审 diff、bump VERSION、更新 CHANGELOG、提交、推送、开 PR。
  Ship workflow: detect + merge base branch, run tests, review diff, bump VERSION,
  update CHANGELOG, commit, push, create PR.
  触发关键词：发版、发布、上线、ship it、ship, deploy, create PR, push to main, merge and push.
  Use when code is ready to ship; invoke instead of pushing/creating PR directly.
allowed-tools:
  - Bash
  - Read
  - Write
  - Edit
  - Grep
  - Glob
  - Agent
  - AskUserQuestion
  - WebSearch
---
```

Use the `Edit` tool.

- [ ] **Step 3: Sanity-check**

Run:
```bash
head -20 ~/Project/open-nous-dev-plugin/skills/ship/SKILL.md
grep -nE '~/.gstack|gstack-config|gstack-telemetry|gstack-update-check|gstack-timeline|~/.claude/skills/gstack' ~/Project/open-nous-dev-plugin/skills/ship/SKILL.md || echo "OK: no infrastructure refs"
```

Note: ship's body contains a small block (around line ~80 of original after preamble) about
"prefix-mode" and `/gstack-ship` naming — search for it:
```bash
grep -n 'gstack-ship\|.claude/skills/gstack' ~/Project/open-nous-dev-plugin/skills/ship/SKILL.md
```
If any matches appear, use `Edit` to remove those lines (they're gstack self-references unsafe to keep). Expected after editing: no matches.

- [ ] **Step 4: Commit**

Run:
```bash
cd ~/Project/open-nous-dev-plugin
git add skills/ship/SKILL.md
git commit -m "feat(skills): add ship skill (cleaned from gstack)"
```

---

### Task A8: Verify repo state and push to GitHub

- [ ] **Step 1: Final structural check**

Run:
```bash
cd ~/Project/open-nous-dev-plugin
find . -type f -not -path './.git/*' | sort
```
Expected output (exact list):
```
./.claude-plugin/marketplace.json
./.claude-plugin/plugin.json
./.gitignore
./CHANGELOG.md
./LICENSE
./README.md
./docs/plans/2026-05-21-implementation.md
./docs/specs/2026-05-21-design.md
./scripts/strip-preamble.sh
./skills/office-hours/SKILL.md
./skills/plan-ceo-review/SKILL.md
./skills/plan-design-review/SKILL.md
./skills/plan-eng-review/SKILL.md
./skills/ship/SKILL.md
```

- [ ] **Step 2: JSON validation**

Run:
```bash
python3 -c "import json; json.load(open('.claude-plugin/plugin.json'))" && echo "plugin.json OK"
python3 -c "import json; json.load(open('.claude-plugin/marketplace.json'))" && echo "marketplace.json OK"
```
Expected: both print `OK`.

- [ ] **Step 3: Confirm working tree clean and log looks right**

Run:
```bash
git status
git log --oneline
```
Expected: `nothing to commit, working tree clean`; log shows 7 commits (scaffold, script, 5 skills).

- [ ] **Step 4: Create the GitHub repo via `gh` and push**

Run:
```bash
gh auth status
```
Expected: shows logged-in as LAVOZDELINFIERNO.

```bash
gh repo create LAVOZDELINFIERNO/open-nous-dev-plugin \
  --public \
  --description "Personal Claude Code dev workflow plugin: office-hours, plan reviews, ship." \
  --source=. \
  --remote=origin \
  --push
```
Expected: prints `https://github.com/LAVOZDELINFIERNO/open-nous-dev-plugin` and pushes commits.

- [ ] **Step 5: Verify remote**

Run:
```bash
git remote -v
gh repo view LAVOZDELINFIERNO/open-nous-dev-plugin --json url,defaultBranchRef
```
Expected: remote set, repo visible on GitHub, default branch `main`.

---

## Phase B — Install and Verify (gstack still present, can compare)

### Task B9: Register marketplace, install, verify

- [ ] **Step 1: Back up `~/.claude/settings.json` first**

Run:
```bash
cp ~/.claude/settings.json ~/.claude/backups/settings.json.before-open-nous-$(date +%Y%m%d)
ls -la ~/.claude/backups/ | tail -5
```
Expected: backup file present.

- [ ] **Step 2: Add the marketplace entry**

Use the `Edit` tool on `~/.claude/settings.json`. Locate the `extraKnownMarketplaces` object (currently contains `anthropic-agent-skills`, `baoyu-skills`, `superpowers-marketplace`, `elon-frameworks`, `openai-codex`). Add a new entry:

`old_string`:
```json
    "openai-codex": {
      "source": {
        "source": "github",
        "repo": "openai/codex-plugin-cc"
      },
      "autoUpdate": true
    }
  },
```

`new_string`:
```json
    "openai-codex": {
      "source": {
        "source": "github",
        "repo": "openai/codex-plugin-cc"
      },
      "autoUpdate": true
    },
    "open-nous": {
      "source": {
        "source": "github",
        "repo": "LAVOZDELINFIERNO/open-nous-dev-plugin"
      },
      "autoUpdate": true
    }
  },
```

- [ ] **Step 3: Validate settings.json**

Run:
```bash
python3 -c "import json; json.load(open('/Users/cuimingjun/.claude/settings.json'))" && echo "settings.json OK"
```
Expected: prints `OK`.

- [ ] **Step 4: Install the plugin from a fresh Claude Code session**

Ask the user to:
1. Quit and restart Claude Code so the new marketplace is registered.
2. Inside Claude Code, run: `/plugin install open-nous-dev-plugin@open-nous`
3. After install, restart Claude Code one more time so the plugin is loaded.

Expected: Claude Code reports the plugin installed.

- [ ] **Step 5: Verify the plugin is loaded**

Ask the user, in a fresh Claude Code session, to confirm:
- The slash commands `/office-hours`, `/plan-ceo-review`, `/plan-eng-review`, `/plan-design-review`, `/ship` are available (autocomplete shows them).
- Triggering one (e.g. `/plan-eng-review`) loads the skill content (no error, no `~/.gstack/` directory created — verify with `ls ~/.gstack/sessions/` shows nothing new).

Also test that a Chinese voice trigger lands the right skill:
- Type "工程评审" — should invoke `/plan-eng-review`.
- Type "发版" — should invoke `/ship`.

- [ ] **Step 6: Confirm no gstack-side effect**

Run:
```bash
ls -la ~/.gstack/sessions/ 2>/dev/null
stat -f "%Sm" ~/.gstack/sessions 2>/dev/null
```
Expected: directory unchanged since last gstack run; new plugin invocations do NOT add files there.

**If anything fails:** STOP. Do not proceed to Phase C. Fix the plugin first.

---

## Phase C — Uninstall gstack and clean every trace

### Task C10: Snapshot pre-clean state for rollback

- [ ] **Step 1: Record everything we're about to touch**

Run:
```bash
SNAP=~/.claude/backups/pre-gstack-removal-$(date +%Y%m%d-%H%M%S)
mkdir -p "$SNAP"
ls ~/.claude/skills/ > "$SNAP"/skills-listing-before.txt
du -sh ~/.claude/skills/gstack ~/.gstack 2>/dev/null > "$SNAP"/sizes.txt
cp ~/.claude/CLAUDE.md "$SNAP"/global-CLAUDE.md
cp ~/Project/legalsuite/CLAUDE.md "$SNAP"/legalsuite-CLAUDE.md
cp ~/Project/legalsuite/.claude/settings.local.json "$SNAP"/legalsuite-settings.local.json
cp ~/Project/rainmaker/.claude/worktrees/docs-dev-guide-and-pmbt-ref/.gitignore "$SNAP"/rainmaker-wt1-gitignore
cp ~/Project/rainmaker/.claude/worktrees/docs-dev-guide-and-pmbt-ref/AGENT.md "$SNAP"/rainmaker-wt1-AGENT.md
cp ~/Project/rainmaker/.claude/worktrees/nt-1227-upgrade/.gitignore "$SNAP"/rainmaker-wt2-gitignore
cp ~/Project/rainmaker/.claude/worktrees/nt-1227-upgrade/AGENT.md "$SNAP"/rainmaker-wt2-AGENT.md
echo "snapshot saved to $SNAP"
ls -la "$SNAP"
```
Expected: snapshot dir contains all 8 backup files. Save the `$SNAP` path — quoted in subsequent rollback notes.

---

### Task C11: Delete the 40 gstack wrapper symlink dirs in `~/.claude/skills/`

The wrapper dirs are everything in `~/.claude/skills/` EXCEPT `gstack/` (main repo) and `find-skills` (a symlink to `.agents/skills/find-skills`, NOT gstack).

- [ ] **Step 1: Enumerate the wrappers to be removed**

Run:
```bash
ls ~/.claude/skills/ | grep -v -E '^(gstack|find-skills|\.DS_Store)$' | sort
```
Expected: prints exactly these 40 names:
```
autoplan benchmark browse canary careful checkpoint codex connect-chrome cso
design-consultation design-html design-review design-shotgun devex-review document-release
freeze gstack-upgrade guard health investigate land-and-deploy learn office-hours
open-gstack-browser pair-agent plan-ceo-review plan-design-review plan-devex-review
plan-eng-review qa qa-only retro review setup-browser-cookies setup-deploy ship
unfreeze
```

(If you count fewer/more, STOP and reconcile — the count was 40 at plan time.)

- [ ] **Step 2: Confirm each is a symlink into the gstack repo (not a regular dir)**

Run:
```bash
for d in $(ls ~/.claude/skills/ | grep -v -E '^(gstack|find-skills|\.DS_Store)$'); do
  if [ -L ~/.claude/skills/"$d"/SKILL.md ]; then
    target=$(readlink ~/.claude/skills/"$d"/SKILL.md)
    case "$target" in
      */gstack/*) echo "OK $d -> $target" ;;
      *) echo "UNEXPECTED $d -> $target  (DO NOT DELETE)" ;;
    esac
  else
    echo "NOT A SYMLINK $d  (DO NOT DELETE)"
  fi
done
```
Expected: all 40 print `OK ... -> .../gstack/...`. If ANY line says `UNEXPECTED` or `NOT A SYMLINK`, STOP and investigate before deleting.

- [ ] **Step 3: Delete the 40 wrapper dirs**

Run:
```bash
for d in $(ls ~/.claude/skills/ | grep -v -E '^(gstack|find-skills|\.DS_Store)$'); do
  rm -rf ~/.claude/skills/"$d"
done
ls ~/.claude/skills/
```
Expected: only `gstack/`, `find-skills`, and `.DS_Store` remain.

---

### Task C12: Delete the gstack main repo and user-data dir

- [ ] **Step 1: Verify gstack repo size and confirm**

Run:
```bash
du -sh ~/.claude/skills/gstack ~/.gstack 2>/dev/null
```
Expected: gstack ~1.4G, .gstack ~13M.

- [ ] **Step 2: Delete the main repo**

Run:
```bash
rm -rf ~/.claude/skills/gstack
ls ~/.claude/skills/
```
Expected: only `find-skills` and `.DS_Store` remain.

- [ ] **Step 3: Delete user-data**

Run:
```bash
rm -rf ~/.gstack
ls -la ~/.gstack 2>&1
```
Expected: `No such file or directory`.

- [ ] **Step 4: Verify freed disk**

Run:
```bash
du -sh ~/.claude/skills/ ~/.gstack 2>/dev/null
```
Expected: `~/.claude/skills/` now tiny (only `find-skills`); `~/.gstack` not found.

---

### Task C13: Wipe `~/.claude/CLAUDE.md`

The file is 41 lines, all gstack content (Browser routing section + 30+ command list).
Per user decision: **delete entirely, do not replace.**

- [ ] **Step 1: Confirm content one more time**

Run:
```bash
cat ~/.claude/CLAUDE.md
```
Expected: 41 lines of gstack-only content. If you see ANY non-gstack content, STOP and tell the user — don't delete blindly.

- [ ] **Step 2: Remove the file**

Run:
```bash
rm ~/.claude/CLAUDE.md
ls -la ~/.claude/CLAUDE.md 2>&1
```
Expected: `No such file or directory`.

Note: Claude Code treats a missing global `CLAUDE.md` as "no global rules", which is exactly what we want.

---

### Task C14: Clean `~/Project/legalsuite/CLAUDE.md`

The file has 288 lines. The gstack contamination is in lines 257-288:
- 257-270: `### gstack — 浏览器与 DevOps` section (delete entirely)
- 271-279: `### codex — 编码委派与独立诊断` section (delete the `/codex`(gstack wrapper) row only)
- 280-288: `### 路由原则` section (delete the gstack-mentioning bullets)

- [ ] **Step 1: Inspect the area to be edited**

Run:
```bash
awk 'NR>=255 && NR<=288 {print NR": "$0}' ~/Project/legalsuite/CLAUDE.md
```
Expected: matches the line numbers above. If layout has shifted since the plan was written, recompute boundaries first.

- [ ] **Step 2: Delete the `### gstack` section (lines 257-270)**

Use the `Edit` tool. `old_string`:
```
### gstack — 浏览器与 DevOps

需要真实浏览器交互、QA 测试、部署验证时使用：

| 技能 | 用途 |
|------|------|
| `/browse` | 浏览器 QA（所有网页浏览用这个，不用 mcp__claude-in-chrome） |
| `/qa` | QA 测试 + 修复 |
| `/investigate` | 系统化 bug 调查 |
| `/design-review` | 视觉审查 + 修复 |
| `/office-hours` | 产品构思（startup + builder 模式） |
| `/document-release` | 扫 diff 同步文档 |
| `/plan-ceo-review` `/plan-eng-review` | 计划 review |

### codex — 编码委派与独立诊断
```

`new_string`:
```
### codex — 编码委派与独立诊断
```

(This collapses the gstack section away while keeping codex section intact.)

- [ ] **Step 3: Edit the codex section to remove the `/codex` gstack wrapper row**

`old_string`:
```
| 入口 | 用途 |
|------|------|
| `codex:rescue`（agent: `codex:codex-rescue`） | **诊断 / 独立判断 / 大块编码委派首选**。openai-codex plugin v1.0.4 起 slash 命令改走 Agent 工具，agent 类型为 `codex:codex-rescue`（双层命名空间）。卡死、要 second opinion、要 consult 都走这条路 |
| `/codex`（gstack wrapper） | 三模式（review / challenge / consult）的旧 wrapper，保留作为补充。**诊断类任务优先 `codex:rescue`**（详见 memory `feedback_codex_agent_over_wrapper`） |
```

`new_string`:
```
| 入口 | 用途 |
|------|------|
| `codex:rescue`（agent: `codex:codex-rescue`） | **诊断 / 独立判断 / 大块编码委派首选**。openai-codex plugin v1.0.4 起 slash 命令改走 Agent 工具，agent 类型为 `codex:codex-rescue`（双层命名空间）。卡死、要 second opinion、要 consult 都走这条路 |
```

- [ ] **Step 4: Edit the routing-principles section to drop gstack bullets**

`old_string`:
```
- **需要思考流程** → superpowers（brainstorming、plan、TDD）
- **需要写代码** → codex
- **需要看浏览器** → gstack（browse、qa、design-review）
- **需要产品视角** → gstack（office-hours、plan-ceo-review）
- **复合任务** → 组合使用（如 superpowers:writing-plans → codex 执行 → gstack:qa 验证）
```

`new_string`:
```
- **需要思考流程** → superpowers（brainstorming、plan、TDD）
- **需要写代码** → codex
- **需要产品视角 / 计划 review** → open-nous-dev-plugin（office-hours、plan-ceo-review、plan-eng-review、plan-design-review）
- **需要看浏览器** → 官方 chrome MCP（`mcp__claude-in-chrome__*`）
- **复合任务** → 组合使用（如 superpowers:writing-plans → codex 执行）
```

- [ ] **Step 5: Verify no gstack references remain**

Run:
```bash
grep -nE 'gstack|\.gstack' ~/Project/legalsuite/CLAUDE.md || echo "OK: clean"
```
Expected: prints `OK: clean`.

---

### Task C15: Clean `~/Project/legalsuite/.claude/settings.local.json`

Remove the 13 entries with gstack paths.

- [ ] **Step 1: Inspect current state**

Run:
```bash
cat ~/Project/legalsuite/.claude/settings.local.json
```
Expected: matches the snapshot — 13 gstack-path Bash permission entries + 4 unrelated entries.

- [ ] **Step 2: Replace the file with the cleaned version**

Use the `Edit` tool with `old_string` set to the entire current file content and `new_string`:
```json
{
  "permissions": {
    "allow": [
      "Bash(cat)",
      "Bash(echo \"exit: $?\")",
      "Bash(lsof -iTCP:34567 -sTCP:LISTEN)",
      "Bash(grep -q \"^$\" /private/tmp/claude-501/-Users-cuimingjun-Project-legalsuite/c283e6a5-9ce8-4b13-970b-421d77681f5d/tasks/b8cj3obkh.output)",
      "Bash(tailscale ping *)"
    ]
  }
}
```

(This drops all 13 gstack-path entries plus the obsolete `codesign` workarounds, while keeping 5 unrelated allowlist entries.)

- [ ] **Step 3: Validate JSON**

Run:
```bash
python3 -c "import json; json.load(open('/Users/cuimingjun/Project/legalsuite/.claude/settings.local.json'))" && echo "OK"
grep -nE 'gstack|\.gstack' ~/Project/legalsuite/.claude/settings.local.json || echo "OK: clean"
```
Expected: both print `OK`.

---

### Task C16: Clean rainmaker worktrees

Two worktrees, two files each: `.gitignore` (one line) + `AGENT.md` (small section).

- [ ] **Step 1: Inspect current state**

Run:
```bash
for f in ~/Project/rainmaker/.claude/worktrees/docs-dev-guide-and-pmbt-ref/.gitignore \
         ~/Project/rainmaker/.claude/worktrees/docs-dev-guide-and-pmbt-ref/AGENT.md \
         ~/Project/rainmaker/.claude/worktrees/nt-1227-upgrade/.gitignore \
         ~/Project/rainmaker/.claude/worktrees/nt-1227-upgrade/AGENT.md; do
  echo "--- $f ---"
  grep -n 'gstack' "$f"
done
```
Expected: matches snapshot (one `.gstack/` line in each `.gitignore`, ~2 lines in each `AGENT.md`).

- [ ] **Step 2: Remove `.gstack/` line from both `.gitignore` files**

Use the `Edit` tool on `~/Project/rainmaker/.claude/worktrees/docs-dev-guide-and-pmbt-ref/.gitignore`:
- `old_string`: `.gstack/` (a line containing just `.gstack/`)
- `new_string`: (empty string, deleting the line)

Repeat for `~/Project/rainmaker/.claude/worktrees/nt-1227-upgrade/.gitignore`.

(If the line has surrounding context — adjacent gitignore entries — include enough context in `old_string` to make it unique. Use `grep -nB1 -A1 '^\.gstack/$'` to find that context first.)

- [ ] **Step 3: Remove gstack mention from both `AGENT.md` files**

For `~/Project/rainmaker/.claude/worktrees/docs-dev-guide-and-pmbt-ref/AGENT.md`:
- Find the lines via `grep -nB1 -A2 'gstack' ~/Project/rainmaker/.claude/worktrees/docs-dev-guide-and-pmbt-ref/AGENT.md`
- Use `Edit` with `old_string` being the entire section:
  ```
  ### 暂不引入 gstack
  
  gstack 是浏览器/QA/部署系列，本项目现阶段无 UI 可 QA。如未来加入 dashboard，再讨论引入 `/browse` 和 `/qa`。
  ```
  and `new_string` being empty (or, if a blank line is needed for layout, a single blank line).

Repeat for `~/Project/rainmaker/.claude/worktrees/nt-1227-upgrade/AGENT.md`.

- [ ] **Step 4: Verify clean**

Run:
```bash
grep -rn 'gstack\|\.gstack' ~/Project/rainmaker/.claude/worktrees/ 2>/dev/null || echo "OK: clean"
```
Expected: prints `OK: clean`.

---

## Phase D — Final verification

### Task D17: Restart Claude Code and verify everything works

- [ ] **Step 1: Restart Claude Code globally**

Ask the user to fully quit and restart Claude Code.

- [ ] **Step 2: Verify no gstack residue in startup**

In a fresh session in `~/Project/open-nous-dev-plugin` (or anywhere), ask Claude Code to list its loaded skills. Expected:
- Plugin `open-nous-dev-plugin@open-nous` is enabled.
- 5 commands (`/office-hours`, `/plan-ceo-review`, `/plan-eng-review`, `/plan-design-review`, `/ship`) are available.
- NO command like `/browse`, `/qa`, `/careful`, `/freeze`, `/cso`, `/gstack-upgrade`, etc. (all gstack-only commands) are available.

- [ ] **Step 3: Smoke test each open-nous skill**

In a Claude Code session, type each slash command and verify the skill loads (e.g. responds with its intro / questions). Try at least one Chinese alias:
- `/office-hours`
- `/plan-eng-review`
- 类似中文："工程评审"
- `/ship`

For each: expected response is the skill's actual prompt content (not "command not found"); no errors mentioning `~/.gstack/`, `gstack-config`, or other infrastructure.

- [ ] **Step 4: Verify `~/.gstack/` stays gone**

Run:
```bash
ls -la ~/.gstack 2>&1
```
Expected: `No such file or directory`. (If a new file appears here after a skill run, a gstack reference was missed somewhere — investigate.)

- [ ] **Step 5: Verify in `legalsuite/`**

Start a Claude Code session in `~/Project/legalsuite/`. Expected:
- No permission prompt about any `~/.claude/skills/gstack/...` path.
- The project's CLAUDE.md routing rules now point to open-nous-dev-plugin + official chrome MCP.

- [ ] **Step 6: Verify rainmaker worktrees**

Start a Claude Code session in each rainmaker worktree (or just check files visually):
```bash
for f in ~/Project/rainmaker/.claude/worktrees/docs-dev-guide-and-pmbt-ref/AGENT.md \
         ~/Project/rainmaker/.claude/worktrees/nt-1227-upgrade/AGENT.md; do
  grep -c gstack "$f" 2>/dev/null
done
```
Expected: both print `0`.

- [ ] **Step 7: Update plugin CHANGELOG and tag v0.1.0**

In the plugin repo:
```bash
cd ~/Project/open-nous-dev-plugin
git status
```
Expected: clean (we already committed everything).

```bash
git tag v0.1.0
git push origin v0.1.0
gh release create v0.1.0 --title "v0.1.0 — initial release" --notes-from-tag
```
Expected: GitHub release created.

- [ ] **Step 8: Save a memory note about the migration**

Per the `auto memory` system in CLAUDE.md, add a project memory at
`~/.claude/projects/-Users-cuimingjun--claude/memory/project_open_nous_dev_plugin.md`
recording:
- The plugin was extracted from gstack v0.17.0.0 commit `23000672`.
- gstack and its 1.4 GB repo + `~/.gstack/` user-data are fully removed.
- legalsuite/rainmaker CLAUDE.md files were updated to reference open-nous-dev-plugin + official chrome MCP instead.

Then update `~/.claude/projects/-Users-cuimingjun--claude/memory/MEMORY.md` to add a one-line pointer:
```
- [open-nous-dev-plugin migration](project_open_nous_dev_plugin.md) — gstack 替换为自托管个人 plugin (2026-05-21)
```

---

## Rollback (if any phase fails before completion)

- **Phase A failure:** delete `~/Project/open-nous-dev-plugin/`. gstack untouched. Start over.
- **Phase B failure (plugin won't load):** remove the `open-nous` marketplace from `settings.json`, restart. gstack still works.
- **Phase C failure mid-way:**
  - To restore gstack: `cd ~/.claude/skills && git clone https://github.com/garrytan/gstack.git`. Then re-create wrapper symlinks using the snapshot file `$SNAP/skills-listing-before.txt`.
  - To restore CLAUDE.md / settings.local.json: `cp` from `$SNAP/...` back to original locations.
  - `~/.gstack/` user-data: there is no backup of this (we accepted that loss); gstack will recreate it on next run.
- **Phase D verification fails:** keep open-nous-dev-plugin (it works), restore whichever gstack pieces are missed via the snapshot.

---

## Self-Review Checklist (executed before finalizing this plan)

- ✅ **Spec coverage:**
  - Spec §2 (in scope: 5 skills + plugin structure + 7-spot cleanup) → Tasks A1-A7, C11-C16
  - Spec §6 (key files) → Tasks A1, A3-A7
  - Spec §8 (pollution map, 7 spots) → C11 (wrappers), C12 (gstack repo + ~/.gstack/), C13 (global CLAUDE.md), C14 (legalsuite CLAUDE.md), C15 (legalsuite settings.local.json), C16 (rainmaker worktrees). ✅ all 7 covered.
  - Spec §9 (8 user-confirmed decisions) → reflected in C13 (no replacement), C14 routing rewrite, C15 keep-codesign-out approach, C16 rainmaker scope.
  - Spec §10 (4 execution phases) → Phase A/B/C/D one-to-one.
  - Spec §11 (5 risks) → Rollback section addresses all 5 cases.

- ✅ **Placeholder scan:** no `TBD`, `TODO`, "implement later". Every Edit has explicit `old_string` / `new_string`; every Bash step has the actual command + expected output. Frontmatter content for each of the 5 skills is fully written out.

- ✅ **Type/name consistency:** `LAVOZDELINFIERNO`, `open-nous-dev-plugin`, `open-nous` (marketplace name), and skill names (`office-hours`, `plan-ceo-review`, `plan-eng-review`, `plan-design-review`, `ship`) used identically everywhere.

- ✅ **Reversibility:** Phase C is gated behind Phase B success. Snapshot in C10 preserves every file Phase C touches. gstack itself is a public repo; can be re-cloned at any time.
