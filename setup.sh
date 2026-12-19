#!/usr/bin/env bash
# Symlink this workspace's config into ~/.claude and ~/.config/opencode so each tool picks it up.
# Idempotent: safe to re-run. Backs up any existing real files it would replace.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
OPENCODE_DIR="${OPENCODE_CONFIG_DIR:-$HOME/.config/opencode}"

# Memory is scoped to a project path, encoded by replacing each "/" with "-".
PROJECTS_DIR="$(cd "$REPO/.." && pwd)"
MEM_SCOPE="${PROJECTS_DIR//\//-}"
MEM_TARGET="$CLAUDE_DIR/projects/$MEM_SCOPE/memory"

link() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  # Already the correct symlink? nothing to do.
  if [ -L "$dst" ] && [ "$(readlink -f "$dst")" = "$(readlink -f "$src")" ]; then
    echo "ok   $dst"
    return
  fi
  # Something else is there: back it up (symlinks are just removed).
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    if [ -L "$dst" ]; then
      rm "$dst"
    else
      mv "$dst" "$dst.bak.$(date +%Y%m%d%H%M%S)"
      echo "     backed up existing $dst"
    fi
  fi
  ln -sfn "$src" "$dst"
  echo "link $dst -> $src"
}

link "$REPO/AGENTS.md"     "$CLAUDE_DIR/CLAUDE.md"
link "$REPO/settings.json" "$CLAUDE_DIR/settings.json"
link "$REPO/memory"        "$MEM_TARGET"

# Skills are linked one by one: ~/.claude/skills may hold other (synced) skills.
# Flat: Claude Code only finds skills/<name>/SKILL.md, so the domain folders stay in the repo.
while IFS= read -r -d '' skill_md; do
  skill="$(dirname "$skill_md")"
  link "$skill" "$CLAUDE_DIR/skills/$(basename "$skill")"
done < <(find "$REPO/skills" -name SKILL.md -print0)

for agent in "$REPO"/agents/*.md; do
  [ -e "$agent" ] || continue
  link "$agent" "$CLAUDE_DIR/agents/$(basename "$agent")"
done

# OpenCode (opencode.json has its own schema; agents are generated from agents/).
link "$REPO/AGENTS.md"  "$OPENCODE_DIR/AGENTS.md"
link "$REPO/opencode.json" "$OPENCODE_DIR/opencode.json"

python3 "$REPO/generate-opencode-agents.py"

for agent in "$REPO"/opencode-agents/*.md; do
  [ -e "$agent" ] || continue
  link "$agent" "$OPENCODE_DIR/agents/$(basename "$agent")"
done

# opencode rejects unknown keys and then won't start; fail here instead.
if command -v opencode >/dev/null; then
  opencode debug config >/dev/null
fi

echo "Done."
