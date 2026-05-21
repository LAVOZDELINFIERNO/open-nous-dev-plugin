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
