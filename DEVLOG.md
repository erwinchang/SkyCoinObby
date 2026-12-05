# Sky Coin Obby 開發記錄文件（DEVLOG）

本文件記錄 **Sky Coin Obby（天空金幣跑酷）** 從專案初始化、架構設計、核心實作、打包工具、版本控制到後續規劃的完整開發歷程，方便追蹤決策脈絡與持續迭代。

---

## 專案基本資訊

| 項目 | 內容 |
| --- | --- |
| **專案名稱** | Sky Coin Obby（天空金幣跑酷） |
| **本機路徑** | `d:\AiWork\RoboxWork` |
| **GitHub 儲存庫** | https://github.com/erwinchang/SkyCoinObby |
| **主分支** | `main` |
| **開發語言 / 規範** | Luau（全面啟用 `--!strict` 靜態型別檢查） |
| **專案架構** | Rojo 專案結構（`default.project.json`）＋ 免 Rojo 直接建置 `.rbxlx` 工具 |
| **目標平台** | Roblox / Roblox Studio |

---

## 開發歷程記錄

### 2026-12-05 — 專案初始化與完整範例遊戲建置

#### 1. 環境檢查與工具評估
- 檢查本機環境：已安裝 `git`，尚未安裝 `rojo`、`aftman`、`rokit`、`lune`、`stylua`、`selene`。
- **決策**：同時維持標準 Rojo 專案結構（方便未來銜接 VS Code + Rojo 開發流程），並額外撰寫 PowerShell 打包腳本 `tools/build_rbxlx.ps1`，讓專案在**未安裝 Rojo** 的情況下也能一鍵產生可直接雙擊開啟的 `SkyCoinObby.rbxlx`。

#### 2. 遊戲與系統架構設計
採用 **Client / Server 分離** 與 **Server 權威驗證** 架構，並以程式化方式建立 3D 場景與 UI，確保專案 100% 由純文字程式碼驅動、易於版控與擴充：

- **Shared（`ReplicatedStorage/Shared`）**
  - `src/shared/GameConfig.luau`（164 行）：集中定義 4 個檢查點、靜態平台、熔岩條、2 座移動平台、超級跳躍彈板、17 枚金幣座標、顏色主題、CollectionService 標籤與數值平衡。
  - `src/shared/Remotes.luau`（61 行）：Server 端自動建立、Client 端安全 `WaitForChild` 取得 4 個 `RemoteEvent`（`RequestSpeedBoost`、`RequestRespawnAtCheckpoint`、`GameNotification`、`SpeedBoostState`）。
- **Server（`ServerScriptService/Server`）**
  - `src/server/Main.server.luau`（60 行）：初始化 Remotes、呼叫建圖與機制控制器、綁定玩家加入/離開與角色生成事件（同時處理 Studio Play Solo 中玩家先於腳本進入的情境）。
  - `src/server/MapBuilder.luau`（339 行）：移除預設 Baseplate、設定天空大氣與光影，程式化生成起點島、4 個 Stage 檢查點、浮空踏板、熔岩障礙、虛空安全回收面、移動平台、跳躍彈板、旋轉金幣、黃金終點島、重玩傳送門與裝飾雲朵，並透過 `CollectionService` 與 `Attribute` 標記互動邏輯。
  - `src/server/PlayerDataManager.luau`（131 行）：建立並維護 `leaderstats`（`Stage`、`Coins`、`Wins`），封裝金幣加減/扣款、進度遞增與檢查點傳送邏輯。
  - `src/server/MechanicsController.luau`（350 行）：統一驅動所有互動事件（金幣收集與 10 秒重生、檢查點切換、熔岩/虛空傳回檢查點、彈板垂直與前向加速、終點獎勵、傳送門重置、Speed Boost 技能扣款與冷卻），並以 `RunService.Heartbeat` 驅動移動平台（同步更新 `AssemblyLinearVelocity` 讓玩家可站立跟隨）與金幣旋轉上下漂浮動畫。
- **Client（`StarterPlayerScripts/Client`）**
  - `src/client/HudController.client.luau`（255 行）：程式化建立 `ScreenGui`，包含左上角即時狀態面板、頂部 Tween 滑動式彩色提示條、底部按鈕列（Speed Boost 含即時倒數與冷卻狀態、快速回檢查點），並綁定 `[E]`、`[R]` 快捷鍵。

#### 3. 打包工具與文件
- 建立 `default.project.json`（35 行）作為 Rojo 同步設定。
- 建立 `tools/build_rbxlx.ps1`（130 行），自動讀取 `src/` 內所有 `.luau` 原始碼，轉義 CDATA 後生成標準 Roblox XML 場景檔 `SkyCoinObby.rbxlx`（1,455 行）。
- 建立 `README.md`（78 行），記載玩法說明、專案結構與兩種啟動方式（直接開 `.rbxlx` 或 Rojo 同步）。

#### 4. 程式審查與細節修正
- **問題修正（Speed Boost 重生後移速遺失）**：在 `src/server/MechanicsController.luau` 補上 `currentBoostEndAt` 與 `CharacterAdded` 監聽，若玩家在加速期間重生，新角色仍會正確繼承剩餘時間的加速狀態；加速時間結束後恢復預設移速並清理紀錄。
- **防作弊與防重複觸發**：所有觸碰事件（熔岩、彈板、終點、傳送門）及 RemoteEvent 請求均在 Server 端加上 Per-Player Debounce，並於 `PlayerRemoving` 釋放記憶體，避免 Memory Leak。

#### 5. 版本控制與遠端發布
- 建立 `.gitignore`（41 行），過濾 Roblox Studio 執行期鎖定檔（如實測出現的 `SkyCoinObby.rbxlx.lock`）、自動存檔、本機建置產物、Wally/Pesde 套件快取與 OS/IDE 暫存檔；保留 `SkyCoinObby.rbxlx` 以便直接開啟體驗。
- 完成本機提交、將主分支設為 `main`、綁定遠端 `https://github.com/erwinchang/SkyCoinObby.git` 並推送至 GitHub：
  - `11a7592` — `add ignore`（新增 `.gitignore`）
  - `58d30d1` — `1st`（初始提交：完整遊戲程式碼、打包工具、`.rbxlx` 與 `README.md`）

---

## 關鍵設計決策（Architecture Decisions）

1. **為何全程程式化建立地圖與 UI？**
   - Roblox 二進位 `.rbxl` 不利於 Git Diff 與程式碼審查；將地圖與 UI 抽成 `MapBuilder.luau` 與 `HudController.client.luau`，加上 `GameConfig.luau` 設定化，可讓所有改動都具備可讀性與可追蹤性。
2. **為何同時保留 `default.project.json` 與 `tools/build_rbxlx.ps1`？**
   - 兼顧「零安裝門檻（直接用 Roblox Studio 開 `SkyCoinObby.rbxlx`）」與「專業工作流（Rojo 即時同步）」。
3. **為何使用 `CollectionService` 標籤搭配 `Attribute`？**
   - 將「物件建立（MapBuilder）」與「互動行為（MechanicsController）」完全解耦，未來若改由 Roblox Studio 手動擺放地圖零件，只要加上相同 Tag 與 Attribute 即可直接沿用全部腳本邏輯。

---

## 驗證與測試紀錄

| 項目 | 驗證方式 | 結果 |
| --- | --- | --- |
| `.rbxlx` 打包腳本 | 執行 `tools/build_rbxlx.ps1` | 通過（成功輸出 `SkyCoinObby.rbxlx`） |
| `.rbxlx` XML 結構 | PowerShell `[xml]` 解析檢查 | 通過（完整包含 5 個頂層服務節點） |
| Rojo 專案設定 | PowerShell `ConvertFrom-Json` 檢查 | 通過（專案名 `SkyCoinObby`） |
| `.gitignore` 規則 | `git check-ignore -v SkyCoinObby.rbxlx.lock` | 通過（確認忽略 `.lock` 鎖定檔） |
| GitHub 遠端同步 | `git log` 檢查 `HEAD -> main, origin/main` | 通過（已推送至 `origin/main`） |
| Roblox Studio 實機遊玩測試 | 待於 Roblox Studio 開啟 `SkyCoinObby.rbxlx` 按 F5 實測 | 進行中 / 建議實測項目見下方 |

### 建議在 Roblox Studio 實機驗證的檢查清單
- [ ] 進入遊戲後角色正確出生於 Stage 1 綠地起點島，且左上角 HUD 顯示 `Stage: 1 / 4`、`Coins: 0`、`Wins: 0`。
- [ ] 撿取金幣後 `Coins` 數值增加、頂部彈出通知、金幣消失並於 10 秒後重生。
- [ ] 踏上 Stage 2～4 檢查點後面板發綠並更新進度；碰觸熔岩或掉落虛空後自動傳送回最新檢查點。
- [ ] 站上 Stage 3 移動平台可隨平台平穩移動；踏上綠色 `SUPER JUMP!` 彈板可順利躍上 Stage 4 高台。
- [ ] 累積 5 枚金幣後按 `[E]`（或點擊按鈕）觸發加速 10 秒並正常進入冷卻倒數；按 `[R]` 可立即返回目前檢查點。
- [ ] 踏上終點島黃金區塊可獲得 `+10 Coins` 與 `+1 Win`；走入藍色傳送門可重置 Stage 為 1 並回到起點重玩。

---

## 後續開發規劃（Roadmap）

- [ ] **繁體中文化**：將遊戲內 3D 招牌文字、HUD 面板、按鈕與 Toast 通知全面改為繁體中文（或支援多語系設定表）。
- [ ] **永久存檔系統**：於 `PlayerDataManager.luau` 整合 `DataStoreService`（搭配 `pcall` 重試與 `BindToClose`），保存玩家 `Coins` 與 `Wins`。
- [ ] **影音回饋強化**：為拾取金幣、檢查點、彈板跳躍、加速與通關加入音效（`Sound`）與粒子特效（`ParticleEmitter`）。
- [ ] **進階玩法擴充**：新增金幣商店（拖尾特效、跳躍強化、造型光環）、計時速通排行榜（Speedrun Timer）與更多主題關卡。
- [ ] **自動化品質工具**：導入 `selene`（Luau Linter）與 `stylua`（Formatter），搭配 GitHub Actions 進行 CI 檢查。

---

## 後續記錄範本

未來每次更新可複製以下格式追加到「開發歷程記錄」最上方：

```markdown
### YYYY-MM-DD — <本次更新標題>
- **變更內容**：
  - ...
- **修正問題**：
  - ...
- **影響檔案**：
  - `src/...`
- **驗證結果**：
  - ...
```
