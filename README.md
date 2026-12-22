# DreamGame_Cake_and_Crocodile

山頂洋房住著一對富豪夫婦和他們的獨生女。女兒想吃蛋糕，可是第一個外送員在半山腰被鱷魚咬進醫院，從此沒人敢送。富豪只好開出懸賞：**誰把蛋糕送上 3 樓陽台，就給一大筆獎金，總共三份。**

這是用 **Godot 4（標準版、GDScript）** 做的單機版本：你和電腦對手各選一個職業，花錢買材料做蛋糕、買車，闖過樓梯迷宮洋房，在有鱷魚的 3 樓陽台交貨。時間到或三份獎金都被領走時，**錢最多的人贏**。

![遊戲畫面](docs/screenshot-play.png)

## 用瀏覽器玩（不用裝 Godot）

儲存庫裡已經放了匯出好的網頁版（`web/` 資料夾）。

- **Windows**：點兩下最上層的 **`啟動網頁版.bat`**，會自動開瀏覽器到 **http://127.0.0.1:8060/** 。玩完關掉黑色視窗即可。
- **Mac／Linux**：在終端機執行 `python3 tools/serve.py`，網址一樣。

伺服器只開在這台電腦自己（127.0.0.1），其他裝置連不到。更多細節（換連接埠、改完怎麼重新匯出）見 [HANDOFF.md](HANDOFF.md)。

---

## 第一次打開（約 5 分鐘）

1. **下載 Godot**：到 <https://godotengine.org/download> 下載 **Godot 4.8 標準版（Standard）**。
   - 不要選「.NET」版本，這個專案用的是 GDScript（長得很像 Python）。
   - Windows 下載後是一個 zip，解壓縮後直接點兩下 `Godot_v4.8-stable_win64.exe` 就能用，不用安裝。
2. **取得專案檔案**：在 GitHub 這個儲存庫頁面按綠色的 **Code → Download ZIP**，解壓縮到你找得到的地方（或用 GitHub Desktop 複製下來）。
3. **匯入專案**：打開 Godot，會看到「專案管理員」。按左上角 **匯入（Import）**，選擇解壓縮資料夾裡的 `project.godot`，再按 **匯入並編輯**。
   - 第一次開啟會花幾秒處理字型和圖示，這是正常的。
4. **開始玩**：按右上角的 ▶（或鍵盤 **F5**）。

> Godot 介面預設是英文。想改中文：選單 **Editor → Editor Settings → Interface → Editor → Editor Language** 選「中文（台灣）」，重新啟動 Godot。

## 操作

| 動作 | 鍵盤 | 手把 | 手機 |
|---|---|---|---|
| 移動 | WASD 或方向鍵 | 左搖桿／十字鍵 | 手指按住畫面拖曳 |
| 空手時飛撲、捧蛋糕時把蛋糕砸出去、拿著餅皮時丟掉 | 空白鍵 或 J | A 鍵 | 右下角圓形按鈕 |

站在料理台旁邊一下就會自動買材料、做好。

## 玩法

1. **選職業**：
   - 蛋糕師：做蛋糕快 40%，走路慢 10%
   - 外送員：跑得快 12%，做蛋糕慢 25%
   - 電腦會選另一個職業。
2. **花錢**：每人起始 $300。餅皮（麵粉）$20、奶油 $20、車 $150。
   - 有車時，在戶外（山腳、山路）跑快 55%，而且開車時蛋糕不會晃；進洋房自動下車。
3. **送蛋糕**：捧蛋糕時變慢、會晃，急轉彎或撞牆會越晃越大，晃過頭就掉在地上（材料錢白花）。
4. **搶別人**：空手時可以飛撲，撞掉對手手上的蛋糕。被追上時，可以把蛋糕砸到對手身上。
5. **鱷魚**：只待在 3 樓陽台，會打瞌睡。醒著時聞得到附近的蛋糕、聽得到飛撲的撞擊聲，也會衝去吃地上的蛋糕。被咬到要付 $60 醫藥費（可以欠錢），回山腳診所躺 2.5 秒。
6. **獎金**：把蛋糕放上 3 樓陽台的交貨餐桌，每份 $400，只有三份。
7. **結束**：三份都被領走，或 5 分鐘到，錢最多的人贏。

## 怎麼調整數值（不用寫程式）

所有數值都在 `data/` 資料夾裡：

| 檔案 | 內容 |
|---|---|
| `data/game_config.tres` | 起始金額、價錢、獎金、比賽時間、移動速度、蛋糕多容易晃、鱷魚、電腦難度 |
| `data/jobs/baker.tres` | 蛋糕師的移動和做蛋糕倍率 |
| `data/jobs/runner.tres` | 外送員的移動和做蛋糕倍率 |

做法：在 Godot 左下角的「檔案系統（FileSystem）」面板點兩下那個檔案 → 右邊「屬性（Inspector）」面板就會列出所有數值，每個數值滑鼠移上去會有中文說明 → 改完按 **Ctrl+S** 存檔 → 按 F5 重玩。

> 在屬性面板裡，數值旁邊出現「↺」圖示代表跟預設值不一樣，按它可以還原。

想新增第三個職業：在 `data/jobs/` 上按右鍵 → **複製（Duplicate）** 一個 .tres，改 `id`（英文）、名稱和倍率，再到 `game_config.tres` 的 **Jobs** 清單裡加上它。

想改地圖：地圖是用文字畫的，在 `scripts/world/level_map.gd` 最上面，每個字元代表一格（檔案裡有每個字元的說明）。

## 專案結構

```
project.godot            Godot 專案設定（視窗大小、按鍵、主題）
scenes/
  main.tscn              主場景：開場 → 選職業 → 比賽 → 結果，以及所有介面
  game.tscn              比賽本身（地圖、角色、特效）
scripts/
  main.gd                遊戲流程、開場劇情文字
  game.gd                比賽規則：移動、飛撲、做蛋糕、交貨、送醫、計時、結算
  intro_view.gd          開場動畫
  actors/courier.gd      參賽者（狀態與畫法）
  actors/crocodile.gd    鱷魚（行為與畫法）
  control/               「誰在控制角色」：玩家、電腦（之後加網路玩家）
  config/                數值設定的欄位定義
  world/level_map.gd     文字地圖與找路
  world/map_view.gd      畫地圖背景
  world/art.gd           共用顏色、字型、小圖案
  ui/                    資訊列、對話卡片、提示、手機觸控
data/                    可調整的數值（見上一節）
web/                     匯出好的網頁版（由 Godot 匯出，不要手改）
tools/serve.ps1          網頁版本機伺服器（Windows）；serve.py 給 Mac／Linux
啟動網頁版.bat           點兩下啟動網頁版
HANDOFF.md               交接說明（含地圖的詳細說明）
ui/theme.tres            按鈕、對話框的外觀
assets/fonts/            jf 粉圓字型（OFL 授權，見 OFL.txt）
```

目前所有圖都是程式畫的（沒有圖片檔），之後有美術素材時，只要改 `courier.gd`、`crocodile.gd`、`map_view.gd` 裡的 `_draw()`，或換成 Sprite。

## 為之後的線上連線預留的設計

之後要做「房間代碼」和朋友連線，這次先把架構分好：

- **控制和規則分開**：每個角色有一個「控制者」（`scripts/control/`），每 1/60 秒交出一個小包裹 `CourierInput`（想往哪走、有沒有按動作鍵）。`game.gd` 只根據這些包裹更新世界。
  - 本機玩家：`PlayerController`（讀鍵盤／手把／觸控）
  - 電腦：`AIController`
  - 之後的線上玩家：新增 `NetworkController`，從網路收到對方的 `CourierInput`。由房主那台跑 `game.gd`，再把結果同步給大家。
- **不只兩個人**：規則都是用「所有參賽者」的清單寫的（撲人、砸蛋糕、推擠、鱷魚），出生點預留 6 個，之後做 6 人混戰時不用重寫規則。
- **隨機數集中**：比賽用自己的隨機數產生器（`game.rng`），之後要同步時比較好處理。

## 匯出到 Steam（PC）與 Android（之後再做）

- 兩個平台都要先在 Godot 選單 **Editor → Manage Export Templates** 下載匯出樣板。
- PC：**Project → Export → Add → Windows Desktop**，匯出成 .exe。上架 Steam 還需要 Steamworks 帳號與 GodotSteam 外掛，到時候再一起設定。
- Android：要另外安裝 Android SDK 與 JDK，並在 Editor Settings 填路徑。專案已經設定成橫向畫面，並使用相容性較好的「Compatibility」繪圖模式，舊手機也跑得動。

## 授權

- 字型：[jf open 粉圓](https://github.com/justfont/open-huninn-font)，SIL Open Font License 1.1（`assets/fonts/OFL.txt`）。
