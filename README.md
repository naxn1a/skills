# pskills

Personal Claude Code plugin with custom skills.

## Install

### Claude Code plugin

Add the marketplace once, then install all skills or only one category.

```
/plugin marketplace add naxn1a/pskills
```

| Plugin | Skills | Install |
|--------|--------|---------|
| `pskills` | All skills below | `/plugin install pskills@pskills` |
| `engineering` | scrutinize | `/plugin install engineering@pskills` |
| `planning` | meeting, architect | `/plugin install planning@pskills` |

Install either `pskills` or the category plugins, not both: the same skill would show up twice under two prefixes.

### skills CLI

Uses [`npx skills`](https://github.com/vercel-labs/skills). It copies or symlinks the skill folders without installing a plugin. It has no categories: pick skills by name. Add `-g` to install for your user instead of the current project.

```bash
# List available skills
npx skills add naxn1a/pskills --list

# Install one category, e.g. planning
npx skills add naxn1a/pskills --skill meeting --skill architect -a claude-code

# Install all skills
npx skills add naxn1a/pskills --skill '*' -a claude-code -y
```

## Update

### Claude Code plugin

In a session:

```
/plugin marketplace update pskills
/reload-plugins
```

Or from your shell:

```bash
claude plugin marketplace update pskills
claude plugin update pskills@pskills
```

Use `engineering@pskills` or `planning@pskills` if you installed a category. Update the marketplace first so Claude Code sees new plugins and skills. The new version loads in your next session, or after `/reload-plugins`.

### skills CLI

```bash
# Check for updates
npx skills check

# Update every installed skill, or only the ones you name
npx skills update
npx skills update meeting architect
```

Add `-g` for skills installed for your user. Skills moved from `skills/<skill>` to `plugins/<category>/skills/<skill>`. If `update` can't find a skill installed before that move, add it again with `npx skills add naxn1a/pskills --skill <skill> -a claude-code`.

## Skills

Every skill runs only when you invoke it: type `/<skill>`. Installed as a plugin, the prefix is the plugin name: `/pskills:<skill>`, or `/engineering:<skill>` and `/planning:<skill>`. Claude never loads them on its own.

### engineering

| Skill | Description |
|-------|-------------|
| [scrutinize](plugins/engineering/skills/scrutinize/README.md) | Outsider-perspective end-to-end review of a plan, PR, or code change |

### planning

| Skill | Description |
|-------|-------------|
| [meeting](plugins/planning/skills/meeting/README.md) | 1:1 meeting that debates one topic to a decision and records only confirmed decisions in `meetings/*.md`; `/meeting end` closes it |
| [architect](plugins/planning/skills/architect/README.md) | Senior Solutions Architect sized to the product's phase (idea, MVP, growth, scale): discovery, capacity and cost math, options compared on trade-offs, one recommendation with labeled facts and assumptions, design docs and ADRs |

## Other installed plugins and skills

Third-party plugins and skills used alongside this one. Not part of this repo.

### Anthropic official

| Plugin | Source | Description |
|--------|--------|-------------|
| `claude-security@claude-plugins-official` | [anthropics/claude-plugins-official](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/claude-security) | Agents that hunt for exploitable vulnerabilities, verify findings, and propose patches; also threat models, scanner triage, and a PR review GitHub Action |
| `commit-commands@claude-plugins-official` | [anthropics/claude-plugins-official](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/commit-commands) | Git commands to commit, push, and open a PR |
| `frontend-design@claude-plugins-official` | [anthropics/claude-plugins-official](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/frontend-design) | Distinctive, intentional visual design for new or reshaped UI that avoids templated AI defaults |
| `security-guidance@claude-plugins-official` | [anthropics/claude-plugins-official](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/security-guidance) | Security warnings on edits and review of diffs and commits for common vulnerabilities |
| `skill-creator@claude-plugins-official` | [anthropics/claude-plugins-official](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/skill-creator) | Create, edit, eval, and benchmark skills |

### Cursor, via the pskills marketplace

Listed in this repo's `.claude-plugin/marketplace.json`. Each is pulled from a folder of [cursor/plugins](https://github.com/cursor/plugins) at install time, so no code lives in this repo. After `/plugin marketplace add naxn1a/pskills`, install each with `/plugin install <plugin>@pskills`.

| Plugin | Source | Description |
|--------|--------|-------------|
| `cursor-team-kit@pskills` | [cursor/plugins: cursor-team-kit](https://github.com/cursor/plugins/tree/main/cursor-team-kit) | Cursor's CI, code review, shipping, control-cli/control-ui, and verification workflows |
| `pstack@pskills` | [cursor/plugins: harness/pstack/claude-code](https://github.com/cursor/plugins/tree/main/harness/pstack/claude-code) | /pstack:poteto-mode router: picks a playbook, plans tasks, delegates to per-role models, and verifies before reporting. 60 skills, ~3.6k always-on tokens, so it ships disabled; enable for large multi-step work. |

### Community

Install every plugin in this table with:

```bash
./scripts/install-plugins.sh <profile>

./scripts/install-plugins.sh default # claude
```

The `<profile>` argument is required and selects which Claude config directory to install into: `default` uses `~/.claude`, and any other name uses `~/.claude-<name>` (for example, `dev` uses `~/.claude-dev`). The script needs the `claude` CLI. It adds each marketplace, installs each plugin, and lists any plugin that failed.

| Plugin | Source | Description |
|--------|--------|-------------|
| `andrej-karpathy-skills@karpathy-skills` | [forrestchang/andrej-karpathy-skills](https://github.com/forrestchang/andrej-karpathy-skills) | Guidelines to reduce common LLM coding mistakes |
| `caveman@caveman` | [JuliusBrussee/caveman](https://github.com/JuliusBrussee/caveman) | Terse caveman voice to cut output tokens, plus commit, review, and compress skills |
| `impeccable@impeccable` | [pbakaus/impeccable](https://github.com/pbakaus/impeccable) | Design commands to shape, critique, audit, and polish frontends (`/impeccable polish`, `/impeccable audit`, ...) |
| `ponytail@ponytail` | [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) | Lazy senior dev mode: smallest complete change, plus review, audit, and debt-ledger skills |
