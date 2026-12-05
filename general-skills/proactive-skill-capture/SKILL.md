---
name: proactive-skill-capture
description: Proactively identify when a user task reveals a repeatable workflow that should be turned into a reusable Codex skill, then create or update that skill. Use when the user asks to preserve workflows as skills, says to make skills whenever useful, or when repeated domain procedures, troubleshooting sequences, scripts, templates, or decision workflows emerge during normal work.
---

# Proactive Skill Capture

## Decision Rule

After completing or while executing a task, consider whether a skill should be created or updated when one or more are true:

- The same multi-step workflow was repeated or is likely to recur.
- The task required non-obvious local environment knowledge, command sequences, file locations, or verification gates.
- A script, template, reference, or checklist would prevent future rework.
- The user explicitly asked to preserve the workflow, automate the pattern, or make skills whenever useful.

Do not create a skill for one-off facts, tiny tasks, or generic knowledge Codex already handles well.

## Workflow

1. Finish the user's primary requested work first unless the skill is needed to complete it safely.
2. If a reusable pattern exists, use `skill-creator` to create or update a personal skill under `${CODEX_HOME:-$HOME/.codex}/skills`.
3. Keep the skill small:
   - Put trigger conditions in the frontmatter `description`.
   - Put only essential workflow instructions in `SKILL.md`.
   - Add scripts only for deterministic repeated commands.
   - Add references only for details that should be loaded conditionally.
4. Validate with `quick_validate.py`.
5. If scripts are added, run syntax checks and at least one representative execution.
6. Report the created or updated skill path and the verification performed.

## Naming

Use short hyphen-case names. Prefer action or domain names that future Codex can recognize from the user's wording, such as `codex-local-health`, `sandals-pricing-workbook`, or `github-watchdog-maintenance`.
