#!/bin/sh
# SessionStart hook: tell Claude Code when the Codex handoff inbox has tasks.
# Prints nothing (and costs nothing) when the inbox is empty.
INBOX="__HANDOFF_DIR__/inbox"
[ -d "$INBOX" ] || exit 0

count=0
list=""
for f in "$INBOX"/*.md; do
  [ -e "$f" ] || continue
  count=$((count + 1))
  topic=$(sed -n 's/^topic:[[:space:]]*//p' "$f" | head -n 1)
  list="$list
- $(basename "$f" .md)${topic:+：$topic}"
done

[ "$count" -eq 0 ] && exit 0
echo "Codex 交接收件匣有 $count 個待處理任務：$list
請在你的第一則回覆開頭用一句話提醒使用者，可以輸入 /handoff 開始處理。不要自行開始執行。"
exit 0
