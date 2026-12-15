# Manual

How this Claude Code setup is meant to be used, and why it looks the way it does. The root `README.md` lists what is installed. This file explains the decisions, the conflicts between plugins, and how to work with them.

Figures were measured on 2026-12-15 with Claude Code 2.1.347, caveman 5.1.0, ponytail 5.4.0, and pstack 0.15.51. Plugins change, so re-measure with `claude plugin details <name>` before relying on a number.

## Contents

1. [The setup at a glance](#1-the-setup-at-a-glance)
2. [Plugin reference](#2-plugin-reference)
3. [Conflicts and how they are resolved](#3-conflicts-and-how-they-are-resolved)
4. [Configuration](#4-configuration)
5. [Token budget](#5-token-budget)
6. [Workflow: project start to delivery](#6-workflow-project-start-to-delivery)
7. [Do and don't](#7-do-and-dont)
8. [Decision log](#8-decision-log)
9. [Maintenance](#9-maintenance)
10. [Troubleshooting](#10-troubleshooting)
11. [Files these plugins write](#11-files-these-plugins-write)
12. [Open questions](#12-open-questions)

## 1. The setup at a glance

Three states. Keep the always-on set small, because everything in it is loaded into every session.

| State | Plugins |
|-------|---------|
| **Always on** | ponytail, security-guidance, scrutinize (pskills), commit-commands, humanizer, skill-creator, impeccable (if you do frontend work), an LSP plugin for your main language, caveman with `defaultMode: manual` |
| **Installed, off until needed** | pstack, cursor-team-kit, claude-security |
| **Removed** | andrej-karpathy-skills (replaced by rules in `~/.claude/CLAUDE.md`), frontend-design (overlaps impeccable), Context7 (not needed) |

Built-in commands that need no install: `/code-review`, `/security-review`, `/init`, `/context`, `/memory`, `/clear`, `/compact`, plan mode (`Shift+Tab`).

## 2. Plugin reference

"Auto" means Claude loads it when a request matches its description, or a hook runs it every session. "Manual" means you call it.

### ponytail (`ponytail@ponytail`)

- **What:** "Lazy senior dev" rules: the smallest complete change, no unrequested abstractions, reuse what exists, never cut validation, security, data-loss handling or accessibility.
- **How it runs:** Auto. A `SessionStart` hook injects the rules every session, and a `SubagentStart` hook injects them into every subagent.
- **Levels:** `lite` builds what was asked and names the smaller option in one line. `full` (default) takes the smallest option that works and skips unrequested features. `ultra` also pushes back on the request before building. `off` disables it.
- **Commands:** `/ponytail-review` (quality review of a change), `/ponytail-audit` (whole repo), `/ponytail-debt` (collects `shortcut:` comments into a ledger), `/ponytail-task-to-pr`.
- **Leaves behind:** `shortcut: <limit>, <when to upgrade>` comments in code. A per-project CSV board (see section 11).
- **Use `full`** when your requests are well specified. **Use `lite`** if broad requests keep coming back with too little built.

### caveman (`caveman@caveman`)

- **What:** Terse "caveman" voice to cut output tokens. Code, commands, paths and error messages stay exact. Security warnings and irreversible actions get full sentences.
- **How it runs:** Auto by default (`SessionStart` hook), unless `defaultMode` is `manual` or `off`.
- **Modes in 5.1.0:** `caveman`, `ultracave`, `megacave`, `off`. As a default you can also set `manual` (starts inactive). **`lite` and `full` are legacy names that both map to `caveman`**, so setting `lite` changes nothing.
- **Commands:** `/caveman`, `/caveman off`, `/caveman status`, `/caveman-commit`, `/caveman-review`, `/caveman-compress <file>`, `/caveman-stats`.
- **Watch out:** `/caveman-commit` triggers on "/commit" and on staging. `/caveman-review` triggers on "review this PR". Both are routed away in `CLAUDE.md` (section 4). `/caveman-compress` overwrites the file and keeps `<file>.original.md`.

### security-guidance (`security-guidance@claude-plugins-official`)

- **What:** Reviews Claude's own changes for vulnerabilities while it works: a pattern check on each edit, a model review of the turn's diff at the end of each turn, and a deeper review on `git commit` / `git push`.
- **How it runs:** Auto, through hooks. Adds no context, but the end-of-turn and commit reviews are extra model calls.
- **Needs:** a git repository (two of the three layers diff the working tree) and Python 3.8+.
- **Tune:** project rules in `.claude/claude-security-guidance.md`, custom patterns in `.claude/security-patterns.yaml`. `ENABLE_CODE_SECURITY_REVIEW=0` keeps only the pattern check. `SECURITY_GUIDANCE_DISABLE=1` turns it off.

### scrutinize (`pskills@pskills`, this repo)

- **What:** Outsider review of a plan, PR or change. Asks first whether the change should exist and whether something simpler would do, then traces the real code path.
- **How it runs:** Auto on "second opinion", "poke holes", "is this the right approach", "simpler way", or `/scrutinize`. It does **not** trigger on a plain "review this", by design.
- **Read-only:** it reports and asks which findings to fix.

### commit-commands (`commit-commands@claude-plugins-official`)

- **Commands:** `/commit-commands:commit`, `/commit-commands:commit-push-pr` (needs `gh`), `/commit-commands:clean_gone`.
- **Why this over caveman-commit:** it stages and commits, follows the repo's commit style, keeps secrets such as `.env` out, and can open the PR. caveman-commit only writes a message.

### humanizer (`humanizer@humanizer`)

- **What:** Rewrites AI-sounding prose without changing meaning.
- **How it runs:** Manual (`/humanizer:humanizer`) or "humanize this".
- **Limit:** its patterns are for English. Expect little effect on Thai text.

### skill-creator (`skill-creator@claude-plugins-official`)

- **What:** Create, edit, eval and benchmark skills. Use it when a lesson keeps repeating and deserves a skill.
- **Writes:** `<skill-name>-workspace/` next to the skill (iterations and eval runs) and `evals/evals.json` inside the skill.

### impeccable (`impeccable@impeccable`)

- **What:** Frontend design: shape, critique, audit, polish, animate. Can keep a `DESIGN.md`.
- **How it runs:** Auto on design and UI work. Has hooks (`SessionStart`, `PostToolUse`, `Stop`).
- **Commands:** `/impeccable polish`, `/impeccable audit`, and others listed by `/impeccable`.

### LSP plugin (for your main language)

- **What:** Real go-to-definition and find-references instead of grep.
- **Cost:** 0 always-on tokens. Saves reads and searches.
- **Install:** install the language server binary first, then the plugin, for example `npm install -g typescript-language-server typescript` and `/plugin install typescript-lsp@claude-plugins-official`. Terminal sessions only.

### pstack (`pstack@pskills`, off by default)

- **What:** `/pstack:poteto-mode` picks a playbook, writes a task list, routes work to per-role models, calls other skills, and demands evidence before reporting. 60 skills, including `interrogate`, `blast-radius`, `tdd`, `figure-it-out`, `swarm`, `arena`, `reflect`, `unslop`, `no-comments`.
- **How it runs:** Manual. The Claude Code build from `cursor/plugins` has **no hooks**, so it never starts on its own.
- **Cost:** about 3,600 always-on tokens, the largest of any plugin here. That is why it ships with `defaultEnabled: false`.
- **Setup:** `/pstack:setup-pstack` writes model choices to `~/.claude/rules/pstack-models.md`.
- **Dependency:** its playbooks call `deslop`, `control-ui` and `control-cli` from cursor-team-kit. Without it, `CLAUDE.md` routes `/deslop` to `/ponytail-review`.

### cursor-team-kit (`cursor-team-kit@pskills`, off by default)

- **What:** 18 skills and 2 agents from Cursor's internal workflows: `verify-this`, `control-ui`, `control-cli`, `deslop`, `fix-ci`, `loop-on-ci`, `get-pr-comments`, `make-pr-easy-to-review`, `review-and-ship`, `what-did-i-get-done`, and more.
- **How it runs:** 16 skills auto-trigger. `pr-review-canvas` and `thermo-nuclear-code-quality-review` are manual only.
- **Doesn't work in Claude Code:** its `.mdc` rules, `workflow-from-chats` (reads Cursor chats). The `ci-watcher` agent uses Cursor-only settings (`model: fast`, `is_background`).
- **Needs:** `gh` for the CI and PR skills.
- **Call by full name** (`/cursor-team-kit:deslop`), because several skills overlap commit-commands and ponytail-review.

### claude-security (`claude-security@claude-plugins-official`, off by default)

- **What:** Multi-agent vulnerability scan of the whole repo, triage of existing findings, threat models, attack-surface analysis, and a PR review GitHub Action.
- **Cost:** about 1,525 always-on tokens, 17 agents, 5 hooks. Too heavy to leave on for occasional use.
- **Writes:** `CLAUDE-SECURITY-<timestamp>/` with findings and patches.

## 3. Conflicts and how they are resolved

| Conflict | What goes wrong | Resolution |
|----------|-----------------|------------|
| karpathy vs ponytail | karpathy says "if unclear, ask". ponytail says "a vague request gets the smallest version". Claude picks whichever is in context. Their simplicity rules duplicate each other. | Remove karpathy. Keep its non-overlapping rules in `CLAUDE.md` and state they override ponytail. |
| caveman vs humanizer, and caveman vs docs | caveman compresses everything, including README and PR text. | `CLAUDE.md` rule: text for people gets full sentences. Run `/caveman off` before writing if output is still terse. |
| ponytail-review vs caveman-review vs review-and-ship | "review this PR" matches more than one skill. | `CLAUDE.md` routing: "review this" goes to ponytail-review. Others only by name. |
| scrutinize vs ponytail-review | "is this overkill?" matches both. | Routing: "should we do this" and "simpler way" go to scrutinize. "Is it correct" goes to ponytail-review. |
| caveman-commit vs commit-commands | caveman-commit triggers on "/commit" and on staging. | Routing: commits go to `/commit-commands:commit`. caveman-commit only by name. |
| frontend-design vs impeccable | Both trigger on UI work. | Keep impeccable, remove frontend-design. Reverse this if you rarely do frontend work and want the lighter one. |
| pstack + ponytail + caveman | Three rule sets pull different ways during planning. | pstack is off by default and manual only. Consider `/caveman off` while poteto-mode plans. |

## 4. Configuration

### `~/.claude/CLAUDE.md` (user scope, every project)

Put this in your home folder's `.claude`, not in a project's `.claude/`. These rules depend on plugins installed on your machine, which teammates may not have. If the file exists, append, don't overwrite. Check that it loaded with `/memory`.

```markdown
## Coding rules (override ponytail where they conflict)
- If a request can be read more than one way, or a wrong guess is costly to undo, state the readings and ask before coding. Only build the smallest version when the request is clear but broad.
- Touch only what the task needs. Mention unrelated dead code; don't delete it unless asked.
- Bug fix: when the project has tests, write a failing test that reproduces it first, then fix.
- For new features and refactors, work in this order: question the requirement, remove what isn't needed, simplify, then speed up, and automate last. Never optimize or automate something that shouldn't exist.

## Honesty and verification
- Never invent APIs, flags, file paths, config keys or versions. Check the code, docs or --help first; if you can't check, say it's unverified.
- If you're unsure, say so and mark guesses as guesses. Don't state them as facts.
- Don't say something works until you've run it (tests, build or the command). If you couldn't run it, say so.
- Report errors, failures and skipped steps plainly. Never weaken a test, skip it, or swallow an error to make things pass.
- After two failed attempts at the same problem, stop and explain what you tried and what you think is wrong, instead of trying random changes.

## Subagents
- Spawn the `code-reviewer` and `caveman:cavecrew-reviewer` agents only when the user names them. Don't pick them on your own for a review request.

## Writing for people
- README, docs, PR descriptions, emails and anything a person will read outside this chat: full, natural sentences, even when caveman is on.

## Skill routing
- "review this" / "code review": use ponytail-review. Use caveman-review only when asked by name.
- "should we do this" / "second opinion" / "simpler way": use scrutinize. If scrutinize isn't installed, use ponytail-review.
- Commits: use /commit-commands:commit. Use caveman-commit only when asked by name.

## pstack
- If a pstack playbook says to run /deslop and cursor-team-kit isn't installed, run /ponytail-review on the diff instead.
```

Optional, if you want replies in Thai:

```markdown
- Reply in Thai. Keep code, commands, commit messages and technical terms in English.
```

Why each rule exists:

- **Coding rules.** The first three keep what karpathy-skills did well (ask when ambiguous, surgical changes, test-first bug fixes) without its conflict with ponytail. The header says which wins. The fourth line keeps the useful part of Musk's five-step algorithm, the *order*. It drops "if you don't add back 10% you didn't delete enough", which is wrong for an agent editing your code.
- **Honesty and verification.** Targets the five failure modes neither plugin covers: invented APIs, confident guesses, "done" without running anything, gaming tests, and random retries.
- **Writing for people.** Stops caveman from leaking into documents.
- **Skill routing.** Gives ambiguous requests one destination. Every skill can still be called by name.
- **pstack.** Only needed if cursor-team-kit is not installed.
- **English.** The plugins' own rules and descriptions are English, so Claude matches English rules to them more reliably.

### Project `CLAUDE.md`

Run `/init` once per project, then trim it to what Claude can't work out alone: build, test and lint commands, team conventions. It loads every session, so keep it short.

### caveman: `~/.config/caveman/config.json`

```json
{ "defaultMode": "manual" }
```

`manual` skips the session-start injection, so only the skill list (~1,370 tokens) is loaded. Turn it on with `/caveman`. Other sources, highest first: `CAVEMAN_DEFAULT_MODE`, a repo's `.caveman/config.json` or `.caveman.json`, then this file.

### ponytail: `~/.config/ponytail/config.json`

```json
{ "defaultMode": "full" }
```

`full` is already the default, so the file is only needed to change it. `PONYTAIL_DEFAULT_MODE` overrides it. Plugin options (the task board, a webhook) are under `/plugin configure ponytail@ponytail`.

### Marketplace (`.claude-plugin/marketplace.json`)

- Cursor plugins come from `cursor/plugins` through `git-subdir` sources. No code is copied into this repo.
- `"defaultEnabled": false` on `pstack` and `cursor-team-kit` installs them switched off (tested).
- Don't set `version` in this repo's `plugin.json`. A fixed version keeps installed copies on the old code until the string changes. Without it, installs follow commits.

## 5. Token budget

Every always-on token is sent with every request. Prompt caching makes the repeats cheap, but they still take context window space and multiply across subagents.

Always-on cost per plugin, from `claude plugin details` plus measured hook output (about 4 characters per token):

| Plugin | Always-on tokens | Notes |
|--------|------------------|-------|
| pstack | ~3,600 | 60 skill descriptions |
| caveman | ~1,370 + ~1,200 hook | Hook part is skipped with `manual` |
| ponytail | ~560 + ~1,300 hook | Plus ~750 per subagent. `lite` saves only ~80 |
| claude-security | ~1,525 | Plus 5 hooks |
| pr-review-toolkit | ~1,600 | Not installed |
| cursor-team-kit | ~900 | |
| impeccable | ~250 | Plus hooks |
| scrutinize | ~170 | |
| humanizer | ~160 | |
| skill-creator | ~90 | |
| commit-commands | ~70 | |
| andrej-karpathy-skills | ~70 | ~630 when the skill loads. Removed |
| frontend-design | ~60 | Removed |
| code-review plugin | ~15 | Not installed. Built-in `/code-review` covers it |
| security-guidance | 0 | Uses extra model calls instead |
| LSP plugins | 0 | |

- Everything enabled: about 11,300 tokens before you type.
- Recommended always-on set: about 3,900 tokens.

Habits that save more than any plugin choice:

1. `/clear` between tasks. One task per session.
2. `/compact` in long sessions before the context fills.
3. Subagents for exploration, so file dumps stay out of the main context. ponytail adds ~750 tokens per subagent.
4. Pick the model per task with `/model`. With pstack, set per-role models in `/pstack:setup-pstack`.
5. Keep both `CLAUDE.md` files short.
6. Write clear requests. ponytail saves most on well-specified work. Vague requests cost more in rework than they save.
7. Check what is loaded with `/context`, and per-plugin cost with `claude plugin details <name>`.

## 6. Workflow: project start to delivery

Enable heavy plugins only for the phase that needs them. Small fixes only need phases 3 to 5.

| Phase | Goal | Tools | Turn on |
|-------|------|-------|---------|
| 0. Set up | Claude knows the project | `/init`, LSP | |
| 1. Requirements | Decide what not to build | `/scrutinize docs/brief.md`, `/ponytail ultra` | |
| 2. Design | Plan before code | plan mode, `/pstack:poteto-mode`, `/impeccable shape`, `threat-model`, `/scrutinize docs/design.md` | pstack, claude-security (sensitive systems) |
| 3. Build | Small slices, one per session | ponytail, security-guidance, `/impeccable polish`, test-first bug fixes | pstack (large work) |
| 4. Verify | Prove it works | `/ponytail-review`, `/security-review`, `/pstack:blast-radius`, `/pstack:interrogate`, `/cursor-team-kit:verify-this`, `/cursor-team-kit:control-ui` | cursor-team-kit (UI checks) |
| 5. PR | Easy to review | `/commit-commands:commit-push-pr`, `/caveman off` then `/humanizer:humanizer` for the description, `/cursor-team-kit:make-pr-easy-to-review` | |
| 6. CI and feedback | Green and addressed | `/cursor-team-kit:fix-ci`, `/cursor-team-kit:loop-on-ci`, `/cursor-team-kit:get-pr-comments`, `/commit-commands:clean_gone` | cursor-team-kit |
| 7. Deliver | Safe and documented | `/claude-security`, `/ponytail-debt` written to `PONYTAIL-DEBT.md`, humanizer for docs, `/cursor-team-kit:what-did-i-get-done` | claude-security |
| 8. Retrospective | Turn lessons into rules | `/pstack:reflect`, skill-creator, `CLAUDE.md` | pstack |

Toggle a plugin:

```bash
claude plugin enable pstack@pskills     # then /reload-plugins in an open session
claude plugin disable pstack@pskills
```

Three kinds of review, three questions:

| Question | Tool |
|----------|------|
| Should this exist? Is there a simpler way? | scrutinize |
| Is it correct, safe, and no bigger than needed? | ponytail-review |
| Is it secure? | `/security-review`, security-guidance, claude-security before release |

## 7. Do and don't

**Do**

- Keep one coding-rules plugin always on (ponytail). Put extra rules in `CLAUDE.md` and say which wins.
- Cut scope with scrutinize in requirements and design. It saves more than late review.
- Run something before believing it works. Read the diff on important work.
- Turn on pstack, cursor-team-kit and claude-security only for the phase that needs them.
- Call overlapping skills by full name (`/<plugin>:<skill>`).
- Use humanizer, with caveman off, for anything people read.
- Keep `scripts/install-plugins.sh` and the README's Community table in sync.
- Turn on auto-update for the `pskills` marketplace (`/plugin` → Marketplaces). Third-party marketplaces default to off.
- Read a skill's `SKILL.md` before installing it, especially from small community repos.

**Don't**

- Don't run two rule sets that disagree (karpathy and ponytail) without a stated priority.
- Don't set caveman to `lite` expecting a lighter mode. In 5.1.0 it is the same as the default.
- Don't leave pstack on all the time. It is the largest always-on cost.
- Don't install pskills both as a plugin and through `npx skills`. You get scrutinize twice.
- Don't fork `cursor/plugins`. Use `git-subdir` sources (section 8).
- Don't put these user-level rules in a project's committed `.claude/CLAUDE.md`. Teammates may not have the plugins.
- Don't let an agent "delete until you have to add back 10%". That rule is for human teams.
- Don't install a whole security marketplace for occasional audits. Install the one skill you need.

## 8. Decision log

| Decision | Why | Rejected alternatives |
|----------|-----|-----------------------|
| ponytail as the always-on coding rules | Larger measured savings, plus review, audit and debt tools | karpathy: smaller measured effect (3 to 10% cheaper, quality unchanged or slightly lower in one benchmark) and conflicts with ponytail. Running both: contradictory guidance. |
| karpathy reduced to 3 `CLAUDE.md` lines | Keeps "ask when ambiguous", surgical changes and test-first fixes. ~200 tokens instead of ~630, and no conflict | Keeping the plugin |
| caveman default `manual` | Skips the ~1,200-token session-start injection. Turn it on only for long sessions | `lite`: same as `caveman` in 5.1.0 |
| ponytail default `full` | Best savings on clear requests. `lite` saves almost no context | `lite` everywhere: only worth it for vague, exploratory requests |
| Own marketplace with `git-subdir` sources, not a fork | No sync bot, no merge conflicts on upstream's `.claude-plugin/marketplace.json`, always current. Tested: installs both plugins | Forking `cursor/plugins` (sync conflicts). Third-party fork `kdoroszewicz/cursor-plugins-claude` (identical content, but lags upstream) |
| pstack and cursor-team-kit `defaultEnabled: false` | ~4,500 tokens saved per session. Tested: installs disabled | Always on |
| cursor-team-kit optional | pstack uses only 3 of its 18 skills. `/ponytail-review` can stand in for `deslop` | Required install |
| claude-security off by default | ~1,525 tokens and 5 hooks for something used before releases | Always on |
| impeccable over frontend-design | Broader (critique, audit, polish, animate, agents) | Both (trigger overlap) |
| No Context7 | Not needed. Free tier is 1,000 calls a month and each lookup adds docs to context | Installing it with usage rules |
| No Trail of Bits marketplace | Official security tools cover normal app work. Its value is deep audits | Optional later: `supply-chain-risk-auditor` only |
| Musk's algorithm: keep the order only | The order (question, delete, simplify, speed up, automate) fits agents that automate too early | Adopting it whole, including aggressive deletion |
| `CLAUDE.md` rules in English | Matches the plugins' own English rules | Thai rules |

## 9. Maintenance

- **Updates.** Cursor plugins follow upstream: cursor-team-kit by upstream commit, pstack by its own `version`. pskills follows this repo's commits as long as `plugin.json` has no `version`.
- **Optional review gate.** To approve every upstream change, pin `sha` on each `git-subdir` entry and bump it through a weekly GitHub Action that opens a PR. Merge to accept. This needs "Allow GitHub Actions to create and approve pull requests" enabled in the repo settings.
- **Adding a plugin.** Add it to the README table and `scripts/install-plugins.sh`. Check its cost with `claude plugin details`. Check its triggers against the routing rules. Update this manual's tables.
- **Removing a plugin.** Remove it from the README, the script, the routing rules and this manual.
- **Re-measure** after major plugin updates. Mode names have changed before (caveman's `lite`/`full`).
- **Portability.** Skills (`SKILL.md`) work in other agents. Hooks, MCP servers and plugin commands don't. To share skills, keep the source in `.agents/skills/` and symlink `.claude/skills` to it, or use `npx skills`. Check the symlink with `ls -la ~/.claude/skills`.

## 10. Troubleshooting

| Symptom | Cause | Fix |
|---------|-------|-----|
| caveman: "packages it lists were not installed ... yarn or pnpm lockfile" | Claude Code installs plugin dependencies only from `bun.lock`, `package-lock.json` or `npm-shrinkwrap.json`. yarn and pnpm are skipped for safety | Core hooks are plain Node and still work. Check with `/caveman status`. Ignore it unless you need caveman's MCP or proxy features. Ask upstream to ship an npm or bun lockfile. |
| "userConfig options not yet set" (ponytail, claude-security) | Optional plugin settings | `/plugin configure <plugin>` if you want them. Safe to ignore. |
| `CLAUDE.md` rules seem ignored | File not loaded, or a stale session | `/memory` to see loaded files. Start a new session. |
| Wrong skill fires | Overlapping descriptions | Call it by full name. Add a routing line to `CLAUDE.md`. |
| Plugin not picking up changes | Pinned `version`, or auto-update off | Remove `version` or bump it. `/plugin marketplace update pskills`. `/reload-plugins`. |
| Private marketplace won't update in the background | Git credential can't be supplied without a prompt | `gh auth login`, then `gh auth setup-git`. |
| `validate` warns "CLAUDE.md at the plugin root is not loaded" | This repo's `CLAUDE.md` is for working on the repo, not plugin content | Expected. Ignore it. |
| Context feels full early | Too many always-on plugins | `/context`, then disable what the current phase doesn't need. |

## 11. Files these plugins write

`~` is your home folder (`/Users/<you>` on macOS). Show hidden folders in Finder with `Cmd+Shift+.`.

| Path | Written by |
|------|-----------|
| `~/.claude/plugins/` (`cache/`, `marketplaces/`, `data/`, `installed_plugins.json`, `known_marketplaces.json`) | Claude Code |
| `~/.claude/settings.json` (`enabledPlugins`, `extraKnownMarketplaces`) | Claude Code |
| `~/.claude/.caveman-active` | caveman (current mode) |
| `<file>.original.md` next to the original | `/caveman-compress` |
| `~/.config/caveman/config.json` | You (optional) |
| `~/.config/ponytail/config.json` | You (optional) |
| `~/.config/ponytail/band/<project>.csv` | ponytail, after each turn while the task board option is on |
| `shortcut:` comments in your code | ponytail |
| `PONYTAIL-DEBT.md` | `/ponytail-debt`, only when asked |
| `~/.claude/rules/pstack-models.md` | `/pstack:setup-pstack` |
| A TSV decision log | pstack `show-me-your-work` (location not confirmed) |
| `~/.claude/security/agent-sdk-venv` | security-guidance, on first run |
| `.claude/claude-security-guidance.md`, `.claude/security-patterns.yaml` | You (optional) |
| `CLAUDE-SECURITY-<timestamp>/` | claude-security |
| `<skill-name>-workspace/`, `evals/evals.json` | skill-creator |

Suggested `.gitignore` additions for projects:

```gitignore
*.original.md
CLAUDE-SECURITY-*/
.claude/claude-security-guidance.local.md
```

## 12. Open questions

Not yet verified. Check before relying on them:

- Whether Claude follows "Writing for people" every time while caveman is on.
- How well the routing rules work when requests are written in Thai.
- How much caveman saves on Thai output.
- Exact invocation names for some impeccable and claude-security skills. Type `/` plus the plugin name to list them.
- Where pstack's `show-me-your-work` writes its TSV log.
- What impeccable's and claude-security's hooks do in sessions where you don't use them.