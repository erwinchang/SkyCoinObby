# Sky Coin Obby - Roblox 範例遊戲

這是一個完整的 Roblox Luau 範例遊戲（**Sky Coin Obby**，天空金幣跑酷）。所有關卡場景、檢查點、移動平台、跳躍彈板、熔岩障礙、旋轉金幣、排行榜（`leaderstats`）以及玩家 HUD 皆透過程式自動建立，無需在 Roblox Studio 手動擺放物件即可直接開玩！

---

## 遊戲特色與機制

1. **4 大關卡階段 + 終點島**：
   - **Stage 1**：起點島與基礎浮空踏板跳躍。
   - **Stage 2**：熔岩橋障礙（碰觸熔岩或掉落虛空會自動傳送回目前檢查點）。
   - **Stage 3**：左右來回移動的平台 + 超級跳躍彈板（Super Jump Pad）。
   - **Stage 4**：高空衝刺踏板 → 終點黃金島（觸碰通關獲得勝利次數 + 獎勵金幣，並可走入藍色傳送門重新挑戰）。
2. **金幣收集與重生系統**：地圖上分布 17 枚旋轉浮動金幣，拾取後自動計入 `leaderstats.Coins`，10 秒後重生。
3. **玩家主動技能與快捷鍵**：
   - **`[E]` 或點擊按鈕**：花費 5 枚金幣發動 **Speed Boost（加速衝刺）**，移速提升至 `30`，持續 10 秒（冷卻 12 秒）。
   - **`[R]` 或點擊按鈕**：立即傳送回目前的檢查點。
4. **自動生成的 HUD 介面**：
   - 左上角狀態面板即時顯示 Stage / Coins / Wins。
   - 頂部滑動式提示通知（撿金幣、抵達檢查點、加速、通關、碰觸熔岩）。
   - 底部技能與重返檢查點按鈕（含即時冷卻倒數）。
5. **Server 權威驗證架構**：金幣、通關、扣款與傳送皆在 Server 端處理並防抖（Debounce），避免作弊與重複觸發。

---

## 專案結構

```text
RoboxWork/
├── default.project.json                  # Rojo 專案設定檔
├── SkyCoinObby.rbxlx                     # 可直接雙擊用 Roblox Studio 開啟的 Place 檔案
├── README.md                             # 本說明文件
├── DEVLOG.md                             # 開發記錄文件（架構決策、歷程、測試與規劃）
├── tools/
│   └── build_rbxlx.ps1                   # 將 src/ 重新打包為 SkyCoinObby.rbxlx 的工具腳本
└── src/
    ├── shared/
    │   ├── GameConfig.luau               # 關卡座標、顏色、數值平衡與標籤設定
    │   └── Remotes.luau                  # RemoteEvent 自動初始化與取得模組
    ├── server/
    │   ├── Main.server.luau              # 伺服器主入口（建圖、玩家生命週期）
    │   ├── MapBuilder.luau               # 程式化生成完整 3D 天空跑酷地圖與光影
    │   ├── PlayerDataManager.luau        # leaderstats 管理、金幣與檢查點傳送
    │   └── MechanicsController.luau      # 金幣/檢查點/熔岩/移動平台/彈板/加速邏輯
    └── client/
        └── HudController.client.luau     # 客戶端 HUD、快捷鍵與通知動畫
```

---

## 如何啟動並遊玩

### 方式一：直接用 Roblox Studio 開啟（最快速，不需安裝 Rojo）

1. 在檔案總管找到專案根目錄的 **`SkyCoinObby.rbxlx`**。
2. 雙擊檔案（或在 Roblox Studio 選擇 **File → Open from File...**）開啟它。
3. 按下上方工具列的 **Play（F5）** 即可開始遊玩！

> 如果你修改了 `src/` 裡面的 `.luau` 程式碼，執行以下指令即可重新產生 `SkyCoinObby.rbxlx`：
> ```powershell
> powershell -ExecutionPolicy Bypass -File .\tools\build_rbxlx.ps1
> ```

### 方式二：使用 Rojo 與 VS Code 即時同步開發（推薦進階開發）

1. 安裝 [Rojo](https://rojo.space/) CLI 與 Roblox Studio 的 Rojo Plugin。
2. 在專案根目錄執行：
   ```powershell
   rojo serve
   ```
3. 在 Roblox Studio 開啟一個空白 Baseplate，點擊 Rojo Plugin 的 **Connect** 即可即時同步所有腳本。

---

## 自訂與擴充建議

- **調整難度 / 新增關卡**：直接修改 `src/shared/GameConfig.luau` 中的 `Checkpoints`、`StaticPlatforms`、`MovingPlatforms`、`JumpPads` 與 `CoinPositions`。
- **加入永久存檔**：可在 `src/server/PlayerDataManager.luau` 整合 `DataStoreService` 保存玩家的 `Coins` 與 `Wins`。
- **加入音效與粒子特效**：在 `src/client/HudController.client.luau` 收到 `GameNotification` 時播放對應的 `Sound`，或在金幣/終點加入 `ParticleEmitter`。
