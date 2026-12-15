---
name: skill-collision-audit
description: Audits installed agent skills for overlapping triggers, duplicates and weak descriptions, then helps resolve them. Use when the user asks to check, clean up, deduplicate or optimize their skills, when skills seem to conflict or the wrong skill keeps firing, and after installing new skills.
---

# Skill Collision Audit

Skills collide when two descriptions match the same kind of request, so the agent picks inconsistently or loads both and receives conflicting instructions. This skill finds those cases and resolves them with the user's approval.

## Process

1. **Run the audit** (read-only):
   ```bash
   python3 ~/.gemini/config/skills/skill-collision-audit/scripts/audit.py
   ```
   Optional: `--threshold 0.25` to catch more overlaps, or pass folder paths to scan other locations.

2. **Read the three sections of the report:**
   - **Duplicates**: the same skill in several folders. Keep one copy (normally `~/.gemini/config/skills`) and propose moving the others to `~/skills-disabled/`.
   - **Possible trigger collisions**: pairs with similar descriptions. The score is only a hint, so open both `SKILL.md` files and judge whether they really compete.
   - **Description problems**: missing, too long (over 1024 characters), too short, or without a clear "use when..." trigger.

3. **For each real collision, propose ONE resolution and ask before acting:**
   - **Disable one**: move it to `~/skills-disabled/<name>` (never delete).
   - **Split roles**: keep both but rewrite the descriptions so each names a distinct situation (for example "planning from a spec" versus "executing an existing plan").
   - **Merge**: only if one skill is a strict subset of the other.

4. **Tighten descriptions** with the `skill-creator` skill if it is installed. A good description states what the skill does, the specific situations that trigger it, and, when a sibling skill exists, what it is NOT for.

5. **Re-run the audit** and confirm the flagged pairs are gone or intentionally kept.

## Rules

- Never delete or move a skill without the user's explicit approval for that specific skill.
- Prefer one workflow system. If skills from several packs each define their own spec, plan, test and review process, recommend keeping one process and disabling the rest.
- Skills the user wrote themselves take priority over third-party ones when they overlap.
- After any change, tell the user to restart the app and start a new conversation so the change takes effect.
