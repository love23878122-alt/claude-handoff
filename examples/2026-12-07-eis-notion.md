---
id: 2026-12-07-eis-notion
created: 2026-12-07 14:30
from: codex
topic: EIS 擬合結果發佈到 Notion
suggested_conversation: EIS 相關的對話
---

## 目標
把本週 EIS 擬合結果整理成一頁 Notion 實驗紀錄，含 Nyquist 圖與等效電路參數表。

## 來源檔案
- ~/Documents/lab/impedance_lab/results.md
- ~/Documents/lab/impedance_lab/figures/nyquist_fit.png

## 目的地
Notion「Research OS > Experiments」資料庫。

## 範圍限制
- 只新增或更新這一頁，不修改其他頁面
- 不更動 Notion 權限或分享設定
- 參數數值照抄 results.md，不自行重算

## 驗收標準
- 先搜尋有沒有同主題頁面；有就更新，沒有才新建
- 參數表的 R_s、R_ct、CPE 數值與 results.md 一致
- 圖片有成功上傳並顯示
- 回傳 Notion 網址，並讀回頁面確認內容
