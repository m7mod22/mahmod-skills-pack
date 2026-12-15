# Mahmod Skills Pack

Mahmod's personal **Antigravity** skills pack: combines the **Conversation History** plugin, custom skills (`skill-pack-router`, `skill-collision-audit`), toggleable domain pack configuration, and CLI tools for managing skills and measuring exact `tiktoken` token usage.

---

## What's Included

### 1. Conversation History Plugin (`skills/`, `hooks/`, `rules/`)
Persistent, portable, priority-ranked conversation history for Antigravity projects. Stores every turn inside the project itself (`<Workspace>_conversation_history.md`, e.g., `Collarms_conversation_history.md`, or a custom project path) so any AI assistant immediately understands project rules and architecture without drowning in unimportant chatter.

- **Unique Project Detection:** Uses `<!-- AGY-CONVERSATION-HISTORY:v1 -->` and `.agents/conversation-history.json`.
- **Smart Startup Tree:**
  - **Found:** Reads the **Priority Index** (`P1` -> `P2` -> `P3`) first and checks for drift (new git commits or unrecorded local sessions).
  - **Missing (New Project):** Asks whether to create `<Workspace>_conversation_history.md` and where in the project folder to place it.
  - **Missing (Existing Project):** Asks whether a file exists elsewhere, or generates one / opts out.
- **Slash Commands:** `/history-pause` and `/history-continue` (per-project or `--global`) to pause tracking and save tokens.
- **Multi-Priority Remembering (`P1`–`P4`):** `P1` hard rules, `P2` architecture/workflow/preferences, `P3` verified outcomes/current state, `P4` archive context, with `[supersedes: Turn N]`, raw-code-dump rejection, and secret redaction.
- **Portable Across Machines:** Installs a self-contained `.agents/plugins/conversation-history/` copy into opted-in projects.

### 2. Custom Skills (`custom-skills/`)
- **`skill-pack-router`:** Lightweight core skill that keeps domain-heavy packs disabled by default to save system-prompt tokens, and asks before enabling a relevant pack (`kicad`, `pcb-pipeline`, `embedded`, `ros2`, `qt`, `security`, `architecture`, `meta`).
- **`skill-collision-audit`:** Scans skill folders for duplicate names, overlapping trigger descriptions (`jaccard` similarity), and missing `"use when..."` triggers.

### 3. CLI Tools & Pack Registry (`tools/`, `config/`)
- **`skill-pack`** — Enable, disable, or inspect toggleable skill packs (`status`, `enable`, `disable`, `only`, `minimal`, `all`) backed by `config/skill-packs.json`.
- **`skill-tokens`** — Exact `tiktoken` (`o200k_base`) token viewer for static skill footprints (`--skills`) and live Antigravity session transcripts (`--watch`, `--session <id>`).
- **`list-skills`** — Lists installed Antigravity skills (`--names`, `--width`).
- **`skill-audit`** — Wrapper around `skill-collision-audit/scripts/audit.py`.

---

## Install on Any Device

### Option 1: One-Command Install (Linux / macOS)
```bash
git clone https://github.com/m7mod22/mahmod-skills-pack.git ~/.gemini/config/plugins/conversation-history && bash ~/.gemini/config/plugins/conversation-history/install.sh
```
*(Cloning into `~/.gemini/config/plugins/conversation-history` keeps the `conversation-history` plugin paths and hooks working seamlessly.)*

### Option 2: One-Command Install (Windows PowerShell)
```powershell
irm https://raw.githubusercontent.com/m7mod22/mahmod-skills-pack/main/install.ps1 | iex
```
Or clone & install explicitly:
```powershell
git clone https://github.com/m7mod22/mahmod-skills-pack.git "$env:USERPROFILE\.gemini\config\plugins\conversation-history"; if ($?) { & "$env:USERPROFILE\.gemini\config\plugins\conversation-history\install.ps1" }
```
*(Installs the plugin, custom skills, `.cmd` CLI wrappers in `%USERPROFILE%\.local\bin`, and adds it to your User `PATH`. On Windows, the portable project setup, `rules/AGENTS.md`, `history_tool.py`, and all CLI tools work natively; the optional `hooks.json` `sh -c` lifecycle hooks are Unix-oriented.)*

### Option 3: Clone Anywhere & Run Installer
```bash
git clone https://github.com/m7mod22/mahmod-skills-pack.git
cd mahmod-skills-pack
bash install.sh
```

### Optional: Exact `tiktoken` Support for `skill-tokens`
`skill-pack`, `list-skills`, and `skill-audit` run with standard Python 3. For exact `tiktoken` counts in `skill-tokens` (and exact counts in `skill-pack status`):
```bash
# Linux / macOS
uv venv ~/.local/share/skill-tokens-venv
uv pip install --python ~/.local/share/skill-tokens-venv/bin/python tiktoken
```
```powershell
# Windows
uv venv "$env:USERPROFILE\.local\share\skill-tokens-venv"
uv pip install --python "$env:USERPROFILE\.local\share\skill-tokens-venv\Scripts\python.exe" tiktoken
```

---

## Verify Installation

```bash
python3 -m unittest discover -s ~/.gemini/config/plugins/conversation-history/tests -v
skill-pack status
skill-tokens --skills --top 10
```

---

## CLI Reference (`history_tool.py`)

```bash
TOOL=~/.gemini/config/plugins/conversation-history/skills/conversation-history/scripts/history_tool.py

python3 "$TOOL" locate --project "."
python3 "$TOOL" init --project "." --install-setup
python3 "$TOOL" install-project --project "." --history-path "<Workspace>_conversation_history.md"
python3 "$TOOL" history-pause --project "."        # or --global
python3 "$TOOL" history-continue --project "."     # or --global
python3 "$TOOL" opt-out --project "."
python3 "$TOOL" append-turn --file "<Workspace>_conversation_history.md" --input "..." --output "..." --points-json '[{"priority":"P1","text":"..."}]'
python3 "$TOOL" sync-index --file "<Workspace>_conversation_history.md"
python3 "$TOOL" validate --file "<Workspace>_conversation_history.md"
python3 "$TOOL" backfill-scan --project "."
```
