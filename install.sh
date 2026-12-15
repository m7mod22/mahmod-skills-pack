#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="${HOME}/.gemini/config/plugins/conversation-history"
SKILLS_DIR="${HOME}/.gemini/config/skills"
META_PACK_DIR="${HOME}/skills-disabled/packs/meta"
BIN_DIR="${HOME}/.local/bin"
CONFIG_DIR="${HOME}/.config"

mkdir -p "$(dirname "$TARGET_DIR")" "$SKILLS_DIR" "$META_PACK_DIR" "$BIN_DIR" "$CONFIG_DIR"

if [ "$SCRIPT_DIR" = "$TARGET_DIR" ]; then
  echo "[mahmod-skills-pack] Plugin already installed at: $TARGET_DIR"
else
  rm -rf "$TARGET_DIR"
  mkdir -p "$TARGET_DIR"
  cp -a "$SCRIPT_DIR"/. "$TARGET_DIR"/
  rm -rf "$TARGET_DIR/.git" "$TARGET_DIR/.state"
  echo "[mahmod-skills-pack] Installed plugin to: $TARGET_DIR"
fi

# Install custom skills
if [ -d "$SCRIPT_DIR/custom-skills/skill-pack-router" ]; then
  rm -rf "$SKILLS_DIR/skill-pack-router"
  cp -a "$SCRIPT_DIR/custom-skills/skill-pack-router" "$SKILLS_DIR/skill-pack-router"
  echo "[mahmod-skills-pack] Installed skill-pack-router -> $SKILLS_DIR/skill-pack-router"
fi

if [ -d "$SCRIPT_DIR/custom-skills/skill-collision-audit" ] && [ ! -d "$SKILLS_DIR/skill-collision-audit" ]; then
  rm -rf "$META_PACK_DIR/skill-collision-audit"
  cp -a "$SCRIPT_DIR/custom-skills/skill-collision-audit" "$META_PACK_DIR/skill-collision-audit"
  echo "[mahmod-skills-pack] Installed skill-collision-audit -> $META_PACK_DIR/skill-collision-audit"
fi

# Install CLI tools
for tool in skill-pack skill-tokens list-skills skill-audit; do
  if [ -f "$SCRIPT_DIR/tools/$tool" ]; then
    cp "$SCRIPT_DIR/tools/$tool" "$BIN_DIR/$tool"
    chmod +x "$BIN_DIR/$tool"
  fi
done
echo "[mahmod-skills-pack] Installed CLI tools -> $BIN_DIR"

# Install default pack registry if missing
if [ -f "$SCRIPT_DIR/config/skill-packs.json" ] && [ ! -f "$CONFIG_DIR/skill-packs.json" ]; then
  cp "$SCRIPT_DIR/config/skill-packs.json" "$CONFIG_DIR/skill-packs.json"
  echo "[mahmod-skills-pack] Installed default pack config -> $CONFIG_DIR/skill-packs.json"
fi

python3 -m unittest discover -s "$TARGET_DIR/tests" -v
echo "[mahmod-skills-pack] Ready! Restart or open any Antigravity session to use it."
