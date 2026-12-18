# CLAUDE.md

## Repo shape

- Claude Code marketplace. Skills are grouped by category: each category is a plugin at `plugins/<category>/` with its own `.claude-plugin/plugin.json`, and each skill is a folder under `plugins/<category>/skills/`.
- The root `.claude-plugin/` holds `marketplace.json` (lists every category plugin) and `plugin.json` for `pskills`, the all-in-one plugin. Its `skills` field points at every category's `skills/` folder. Adding a category means adding it in both files.
- Discover current skills and files by listing directories. Do not rely on memory or this file for names.

## Skill conventions

- Write all skill content and docs in English.
- Every skill folder has `SKILL.md` (instructions for Claude) and `README.md` (description for humans). Add `references/`, `assets/`, `scripts/`, or `evals/` only when needed.
- Keep `SKILL.md` lean. Move long templates or reference material into `references/` and point to it.
- Each skill's description states exactly when it triggers. Keep it narrow if the skill should run only on direct invocation.
- When editing a skill, keep its core rules intact. Do not weaken constraints the skill exists to enforce.

## Docs sync

- Root `README.md` only lists skills: name, link to the skill's `README.md`, one line. Explain skills in their own `README.md`, not the root. The "Other installed plugins and skills" section is the one exception: it lists third-party plugins used alongside this one. Keep its Community table in sync with the list in `scripts/install-plugins.sh`: when adding or removing a row, add or remove the matching `"owner/repo plugin@marketplace"` entry in the script.
- After adding, removing, or changing a skill, update in the same change:
  1. That skill's `README.md`
  2. The skill list in root `README.md`
  3. Manifest descriptions that mention the skill list: the category's `plugin.json`, root `plugin.json`, and `marketplace.json`

## Working efficiently

- Read the files a change touches before editing. Search before creating: reuse existing structure and patterns.
- Make the smallest change that fully solves the task. Do not add files, fields, or sections nobody asked for.
- Validate what you can after edits (JSON parses, paths in links exist).
- Do not invent facts, URLs, or versions. Verify, or say it is unverified.
- Report what changed, what was not checked, and any risk.
