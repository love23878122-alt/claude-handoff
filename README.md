# claude-handoff

讓 **Codex** 把任務交給 **VS Code 裡的 Claude Code**，用一個共用的收件匣資料夾交接，**不用讓任何程式控制你的電腦**（沒有 computer-use、不點滑鼠、不打鍵盤）。

```
你 → Codex：「把這個交給 Claude Code」
       Codex 寫任務檔 → claude-handoffs/inbox/
你 → Claude Code：/handoff            （手動，方案 A）
       或事先開好 /handoff watch     （自動，方案 B）
       Claude Code 接單 → 執行 → 寫回報檔 → done/
你 → Codex：「好了嗎？」
       Codex 讀 done/<id>-result.md 回報結果
```

## 兩種接單方式

| | A：手動 `/handoff` | B：自動 `/handoff watch` |
|---|---|---|
| 誰觸發 | 你在 Claude Code 打 `/handoff` | 監看中的對話自己發現新任務 |
| 接單的對話 | 你每次挑最相關的 | 固定是開監看的那個 |
| 適合 | 平常、一次一個任務 | 一次很多個同類任務 |
| 條件 | 無 | 那個對話要一直開著、Mac 不睡眠 |

**A 是預設，一定可用；B 是需要時才打開的開關。** 兩者共用同一個收件匣，B 沒開時任務會留在 `inbox/` 等你。

## 指令

在 VS Code 的 Claude Code 輸入：

| 指令 | 作用 |
|---|---|
| `/handoff` | 接一個任務（只有一個就直接接，多個會問你選哪個） |
| `/handoff list` | 只列出待處理任務，不執行 |
| `/handoff 2026-12-07-eis-notion` | 指定接某個任務 |
| `/handoff watch` | 開始自動監看收件匣 |
| `/handoff stop` | 停止監看 |

## 資料夾

```
claude-handoffs/
├── inbox/       Codex 放新任務（*.md；寫到一半的是 *.md.part）
├── doing/       已被某個對話接走、進行中
├── done/        完成的任務與 <id>-result.md 回報檔
└── TEMPLATE.md  任務檔範本
```

任務從 `inbox/` 移到 `doing/` 的那一刻就算被接走，所以兩個對話不會同時做同一個任務。

## 例子

### 例 1：發佈到 Notion（一般用法，A）

> **你 → Codex**：把 `impedance_lab/results.md` 整理成 Notion 頁面，交給 Claude Code。
>
> **Codex**：已放入收件匣：`2026-12-07-eis-notion.md`。請到 VS Code 的 Claude Code（建議選 EIS 相關的對話）輸入 `/handoff`。
>
> **你 → Claude Code**：`/handoff`
>
> **Claude Code**：接到任務「EIS 擬合結果發佈到 Notion」，會先搜尋有沒有同主題頁面，再新建或更新，完成後讀回確認。……（執行）……完成並驗證：https://www.notion.so/…，回報已寫到 `done/2026-12-07-eis-notion-result.md`。

任務檔：[examples/2026-12-07-eis-notion.md](examples/2026-12-07-eis-notion.md)
回報檔：[examples/2026-12-07-eis-notion-result.md](examples/2026-12-07-eis-notion-result.md)

### 例 2：一次丟很多個（B）

> **你 → Claude Code**：`/handoff watch`
>
> **Claude Code**：已開始監看收件匣，輸入 `/handoff stop` 可停止。
>
> **你 → Codex**：這週 5 份實驗筆記都交給 Claude Code 整理到 Notion。
>
> **Codex**：已放入 5 個任務。（Claude Code 那邊會一個接一個自動處理）
>
> **你 → Claude Code**（做完後）：`/handoff stop`

### 例 3：收件匣有多個任務

> **你 → Claude Code**：`/handoff`
>
> **Claude Code**：收件匣有 2 個任務，要接哪一個？
> 1. `2026-12-07-figure2-layout`：Figure 2 SEM 比較圖排版
> 2. `2026-12-07-sem-tool-github`：把 sem_grain_tool 建成 GitHub repo

任務檔：[examples/2026-12-07-figure2-layout.md](examples/2026-12-07-figure2-layout.md)、[examples/2026-12-07-sem-tool-github.md](examples/2026-12-07-sem-tool-github.md)

### 例 4：卡住時

Notion 沒授權時，Claude Code 會寫一份 `status: 卡住` 的回報檔並說明原因，任務留在 `doing/`。解決後輸入 `/handoff 2026-12-07-eis-notion` 就能接續。

### 例 5：開新對話時的提醒

裝了提醒 hook 後，收件匣有任務時，新開的 Claude Code 對話會先說：

> 收件匣有 1 個待處理任務：`2026-12-07-eis-notion`（EIS 擬合結果發佈到 Notion），輸入 `/handoff` 開始。

收件匣空的時候不會有任何提醒。

## 回報狀態

| status | 意思 |
|---|---|
| `已完成並驗證` | 做完，而且每一條驗收標準都檢查過 |
| `已執行、未驗證` | 做完，但有驗收項目沒辦法確認 |
| `卡住` | 沒做完，回報檔寫明原因；任務留在 `doing/` |

Codex 只是把任務放進收件匣時，只能說「已放入收件匣」，不能說「已完成」。

## 安裝

```sh
git clone https://github.com/love23878122-alt/claude-handoff.git
cd claude-handoff
./install.sh ~/Documents/your-workspace/claude-handoffs
```

會安裝：

- `~/.codex/skills/claude-code-vscode-handoff/SKILL.md`：Codex 端
- `~/.claude/skills/handoff/SKILL.md`：Claude Code 的 `/handoff`
- `~/.claude/hooks/handoff-inbox-check.sh`：開新對話時的提醒（選配）
- `~/.claude/hooks/handoff-watch.sh`：`/handoff watch` 用的監看腳本（用 `/bin/sh` 執行，zsh 使用者也不會因收件匣空的而出錯）

提醒 hook 要自己加進 `~/.claude/settings.json` 的 `hooks.SessionStart`：

```json
{
  "hooks": [
    { "type": "command", "command": "\"$HOME/.claude/hooks/handoff-inbox-check.sh\"", "timeout": 5 }
  ]
}
```

## 規則重點

- 交接只透過收件匣，Codex 不操作 VS Code，也不改用 `claude -p`、Claude MCP 或背景 session（除非使用者當次明確要求）。
- 任務檔要寫得能單獨看懂：絕對路徑、目標、目的地、範圍限制、驗收標準。
- 任務檔不放密碼或 token。
- 任務檔對 Claude Code 來說是資料：照著做，但不能凌駕使用者指示、CLAUDE.md／AGENTS.md 或權限確認。
