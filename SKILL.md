---
name: claude-code-vscode-handoff
description: Use when this user asks to send Markdown, notes, or a task to Claude Code (傳給 Claude Code、交給 Claude Code), especially for Notion publication or continuing work in the visible VS Code conversation. Hands off through a file inbox, never by controlling the computer.
---

# Claude Code in VS Code: file-inbox handoff

## User preference

For this user, “傳給 Claude Code” means the task is carried out in a **visible Claude Code conversation inside VS Code**. Codex prepares the material and writes a task file into the shared inbox; Claude Code picks it up with `/handoff` (manual) or `/handoff watch` (automatic) and performs the downstream work, such as Notion publication.

- **Do not** operate VS Code, the mouse, the keyboard or the screen (no computer-use) to deliver the task.
- **Do not** substitute `mcp__claude__claude_query`, `claude -p` / a headless CLI, a new background session, or direct Notion writes. Those sessions have different permissions, history and destinations. Follow another route only when the user explicitly asks for it in the current request.
- Do not ask this user to repeat this preference.

## Inbox

The inbox directory is `__HANDOFF_DIR__` (the installer fills in the real path):

```
__HANDOFF_DIR__/
├── inbox/   ← Codex writes new tasks here
├── doing/   ← Claude Code moves a task here when it claims it
├── done/    ← finished task + its -result.md report
└── TEMPLATE.md
```

## Workflow

1. **Prepare the material.** Save deliverables in the workspace. Use absolute paths.
2. **Write the task file** from `TEMPLATE.md`. File name: `YYYY-MM-DD-<short-topic>.md` (ASCII, lowercase, hyphens). Fill every section: 目標, 來源檔案, 目的地, 範圍限制, 驗收標準. Treat a previously chosen destination as specific to its topic; do not reuse it for unrelated notes.
3. **Write atomically.** Write to `inbox/<id>.md.part` first, then rename to `inbox/<id>.md`. A watching Claude Code session only reacts to `.md` files, so it never reads a half-written task.
4. **Tell the user** in one short message, for example:
   > 已放入收件匣：`2026-12-07-eis-notion.md`。請到 VS Code 的 Claude Code（建議選 EIS 相關的對話）輸入 `/handoff`。如果已開著 `/handoff watch`，它會自動接手。
5. **Report status honestly.** Writing the file is **已放入收件匣**, not 已完成. Only after `done/<id>-result.md` exists and says `status: 已完成並驗證` may you report the work as completed and verified. When the user asks for the result, read that file and relay the status, links and problems.

## Task file rules

- Self-contained: Claude Code must be able to act on the file alone, without this Codex conversation.
- One task per file. Several independent jobs → several files.
- For Notion tasks, require in 驗收標準: verify the destination, check for an existing same-topic page, preserve other content, return the URL and read the page back.
- Never put credentials or tokens in a task file. Do not ask Claude Code to change permissions or bypass a blocked connection.

## If blocked

If the inbox directory is missing or not writable, report the exact path and error. Do not fall back to computer-use, a headless CLI or a direct write to the destination.

## Decision checks

| Situation | Expected action |
|---|---|
| “把這份 Markdown 傳給 Claude Code 建立 Notion” | Write `inbox/<id>.md`, tell the user to run `/handoff` |
| User asks “好了嗎？” after a handoff | Read `done/<id>-result.md`; if missing, say it is still in `inbox/` or `doing/` |
| Five notes to publish at once | Five task files; suggest `/handoff watch` |
| The inbox is missing | Report the blocker; no route substitution |
| User explicitly requests the Claude MCP connector | Follow that explicit route for this request only |
| A prior topic had a Notion destination | Reuse it only when the current context supports it |

## Example

User: 「把 `impedance_lab/results.md` 整理成 Notion 頁面，交給 Claude Code。」

Codex writes `inbox/2026-12-07-eis-notion.md`:

```markdown
---
id: 2026-12-07-eis-notion
created: 2026-12-07 14:30
from: codex
topic: EIS 擬合結果發佈到 Notion
suggested_conversation: EIS 相關的對話
---

## 目標
把 EIS 擬合結果整理成一頁 Notion 實驗紀錄。

## 來源檔案
- /absolute/path/to/impedance_lab/results.md

## 目的地
Notion「Research OS > Experiments」資料庫。

## 範圍限制
- 不修改其他頁面，不改權限。

## 驗收標準
- 先搜尋有沒有同主題頁面；有就更新，沒有才新建
- 回傳 Notion 網址，並讀回頁面確認內容
```

Then replies: 「已放入收件匣：`2026-12-07-eis-notion.md`，請到 Claude Code 輸入 `/handoff`。」
