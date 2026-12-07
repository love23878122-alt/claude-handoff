#!/bin/sh
# Install the Codex → Claude Code file-inbox handoff on this Mac.
#
#   ./install.sh /path/to/claude-handoffs
#
# Creates the inbox folders, installs the Codex skill, the Claude Code /handoff
# skill and the SessionStart reminder script, with the inbox path filled in.
# It does NOT edit ~/.claude/settings.json; see README for the hook snippet.
set -eu

if [ $# -ne 1 ]; then
  echo "用法：./install.sh /path/to/claude-handoffs" >&2
  exit 1
fi

HERE=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$1"
DIR=$(cd "$1" && pwd)
case "$DIR" in *"|"*) echo "路徑不能含有 | 字元" >&2; exit 1 ;; esac

CODEX_SKILL="$HOME/.codex/skills/claude-code-vscode-handoff"
CLAUDE_SKILL="$HOME/.claude/skills/handoff"
HOOK="$HOME/.claude/hooks/handoff-inbox-check.sh"

fill() { sed "s|__HANDOFF_DIR__|$DIR|g" "$1" > "$2"; }

mkdir -p "$DIR/inbox" "$DIR/doing" "$DIR/done" "$CODEX_SKILL" "$CLAUDE_SKILL" "$(dirname "$HOOK")"
[ -e "$DIR/TEMPLATE.md" ] || cp "$HERE/templates/TEMPLATE.md" "$DIR/TEMPLATE.md"

fill "$HERE/SKILL.md"                  "${CODEX_SKILL}/SKILL.md"
fill "$HERE/claude/handoff/SKILL.md"   "${CLAUDE_SKILL}/SKILL.md"
fill "$HERE/hooks/handoff-inbox-check.sh" "$HOOK"
fill "$HERE/hooks/handoff-watch.sh" "$(dirname "$HOOK")/handoff-watch.sh"
chmod +x "$HOOK" "$(dirname "$HOOK")/handoff-watch.sh"

echo "已安裝："
echo "  收件匣        ${DIR}/{inbox,doing,done}"
echo "  Codex skill   ${CODEX_SKILL}/SKILL.md"
echo "  /handoff      ${CLAUDE_SKILL}/SKILL.md"
echo "  提醒 hook     ${HOOK}（需在 ~/.claude/settings.json 的 SessionStart 加入，見 README）"
