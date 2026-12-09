# Platform Genesis Showcase v2 最終發布驗收紀錄

結案日期為 2026-12-10（Asia/Taipei）。公開交付包含 Showcase v2 英文與繁中展示、六份 PED 的十二份核准雙語文件及可追溯的歷史證據。v1 保留為歷史展示入口。私人面試準備在獨立工作區進行。 [公開站點](https://junwu0615.github.io/Platform-Genesis/)

## 工程交付週期

已完成工程證據稽核、雙語 Showcase 實作與精修、工程文件審閱、受控修訂、繁中在地化、英文標準化、雙語一致性驗收、Evidence Reference 同步、本機與 GitHub 遠端發布驗收、正式部署、公開 Smoke Test、發布後文件排版調整及 OG 封面整合。

Engineering Documentation Review 的 28 項 Technical Findings 已逐項審閱與裁決，原始分析及決策保留於審閱紀錄。PED-07 至 PED-12 各有 EN／ZH 核准版，共十二份。核准內容涵蓋量測口徑、情境範圍、歷史 PASS 與已知限制。 [工程文件審閱與裁決](./engineering-documentation-review.md#最終人工驗收--controlled-revision--narrative-refinement) · [雙語文件驗收](./engineering-documentation-localization.md) · [歷史證據索引](./engineering-evidence-audit.md)

## 最終基線與部署證據

| 用途 | SHA |
|---|---|
| Historical Evidence | `f8c07986c4f0f68aa5258c767cac4cb8f3647e8c` |
| Approved Documentation | `63d6fbc7828283d3faef75b47f36d5ed8af544ad` |
| Release Candidate | `58a3d456c131b951349f4679173753fcf34bd40d` |
| Initial Production Release | `180f7917c9b7f2fdaf0a5565147044765040de48` |
| Post-release Refinement | `23d99b51506be43f3e0897c83f01d685c0c4d262` |
| Final Production Release | `10b21bfa58ccead459a05a3708cc6d2a20653287` |

結案文件寫入前，本機 `main` HEAD、GitHub 遠端 `main` HEAD、最新成功的 Pages Deployment 與其 Actions Run 均指向 Final Production Release。工作樹與暫存區乾淨，本機追蹤分支差異為 `+0 / -0`。部署 ID 為 `8417957339`。後續結案文件提交的 SHA 應另行記錄，正式部署 SHA 依成功的 Pages Deployment 記錄確認。 [最終發布提交](https://github.com/Junwu0615/Platform-Genesis/commit/10b21bfa58ccead459a05a3708cc6d2a20653287) · [最終成功部署](https://github.com/Junwu0615/Platform-Genesis/actions/runs/48366544276) · [首次成功部署](https://github.com/Junwu0615/Platform-Genesis/actions/runs/48353579529)

## 首次發布驗收

| 階段 | 已完成的驗收 |
|---|---|
| Phase A | 唯讀盤點兩頁的歷史來源、核准文件目標與各語言行號。既有 44 個固定歷史 SHA 引用均可在 Git 定位。 |
| Phase B | 同步 32 筆主要 Reader 行號、12 個核准全文入口與 8 筆補充定位。44 個歷史引用保留原網址。 |
| Phase C1 | 候選版本的本機 Git、凍結資源及 Pages 組裝驗證完成。Chromium 驗證根入口、v1／v2、32 個英繁 Reader 深連結、語言切換、資源及 v1 日夜模式。累積空白檢查與瀏覽器限制依原始結果及人工裁決保留。 |
| Phase C2 | 在 GitHub 驗證 96／96 筆引用可達且文件內容相符。72／72 筆行號引用在 Chromium 實際高亮並定位，對應 56 個不同網址。24 筆全文入口無行號片段。 |
| 合併後 | PR #1 以 merge commit 合併，初次正式發布的 Git tree 與 Release Candidate 完全一致，核准與歷史 SHA 均保留於祖先歷史。 |
| Phase C3 | 首次正式部署的 build、deploy 與 SHA 驗證步驟成功。公開站點通過根入口、v1 舊 URL／hash 路由、英繁切換保留 hash、Reader 展開與重點抽測。96 筆公開引用與驗收版一致，抽測三筆 GitHub 行號連結均正確高亮。驗證公用資源、36 個歷史附件位元組及一個 GIF 瀏覽器解碼。冷快取 `#cli` 定位限制依原結果保留。 |

[合併 PR](https://github.com/Junwu0615/Platform-Genesis/pull/1)

## 歷史證據與 v1 保全

- 歷史實驗附件及原始 PED 引用固定於 Historical Evidence SHA。Phase C1 核對根 `assets/` 共 67 個檔案逐位元一致，36 個不同歷史附件可定位。Phase C3 核對這 36 個公開附件與驗收版逐位元一致。後續排版及封面增量未變更根 `assets/`。
- 首次發布時，v1 HTML、架構圖、播放清單及兩首 MP3 均通過原始位元組比對。最終發布在 v1 HTML 加入 9 行 OG／Twitter metadata，並新增封面 PNG，屬人工核准的保全例外。移除 OG／Twitter 標籤後，最終 v1 HTML 與首次發布版逐位元一致。既有頁面內容、CSS、JavaScript、功能程式、架構圖及音訊資源沿用原版本。

## 發布後增量與實測

| 增量 | 實際變動與驗證 |
|---|---|
| 文件排版與佔位檔 | `f810377` 刪除五份 PED 的 22 個空白行，非空白行、工程主張、數據及內嵌連結維持原樣。`23d99b5` 移除 `site/zh-TW/.gitkeep`。兩版暫存 Pages 組裝的 80 個共同產物逐位元一致，唯一差異是佔位檔。 |
| Open Graph 封面 | v1 新增封面及分享標籤，v2 EN／ZH 更新分享標籤並共用封面。兩個 PNG 路徑指向相同位元組，各為 1734 × 907 px、2,055,218 bytes。暫存 Pages 組裝通過且含兩份封面。 |
| 最終正式部署 | Actions 與 Pages 部署紀錄指向 `10b21bfa…` 且成功。三份公開 HTML 與該版 Git blob 一致，兩個公開封面均回傳 HTTP 200、`image/png`，且逐位元一致。OG／Twitter 圖片均使用絕對 HTTPS 網址。 |
| 回歸範圍 | 核對 96 筆固定引用維持原樣，封面提交未變動十二份 PED、既有歷史附件、Build Script 或 Workflow。首次發布的全量瀏覽器與遠端行號驗收沿用原紀錄。最終 SHA 執行的是封面及差異所需的局部驗收。 |

## 人工裁決與原始狀態

| 項目 | 原始結果與最終人工裁決 |
|---|---|
| OG Cover Integration | **ACCEPTED**。公開圖片存取及位元組比對通過。 |
| Showcase v1 Metadata Modification | **APPROVED PRESERVATION EXCEPTION**。例外涵蓋本次 metadata 與新增封面資源。 |
| Existing Twitter Card Configuration | **ACCEPTED AS INTENDED**。三頁維持 `summary`。圖片寬高標籤未宣告。 |
| CRLF／Whitespace | **ACCEPTED RELEASE EXCEPTION**。Phase C1 累積差異的預設 `git diff --check` 為 **FAIL**，2300 筆提示；允許 CRLF 後仍有 72 筆文件空白問題。OG 增量的預設檢查為 **FAIL**，v1 新增 9 行 CRLF 被回報；使用 `core.whitespace=cr-at-eol` 重跑則通過。 |
| Vault 示範密碼 | **ACCEPTED AS INTENDED**。人工確認為示範用途。 |
| PED-08 CLI 雙語欄名 | **ACCEPTED AS INTENDED**。核准版保留雙語欄名，歷史原始輸出仍可追溯。 |
| v1 冷快取 Anchor 定位 | **ACCEPTED KNOWN LIMITATION**。URL 與目標路由通過，停用快取時的 `#cli` 視窗定位為 **FAIL**。圖載入後約位於 1000 px 視窗下方 30 px，首次正式部署重現。 |
| 320 px 水平溢出 | **ACCEPTED KNOWN LIMITATION**。v1 溢出 4 px，v2 EN 溢出 2 px，這兩項版面檢查為 **FAIL**。v2 ZH 通過。 |
| 未測瀏覽器及媒體 | **NOT EVALUATED**。Firefox、Safari、實體手機及第三方影片播放未測。X 與其他社群平台的實際卡片渲染、裁切、快取及根網址預覽均未實測。 |

## 回滾與發布狀態

若需撤回封面，先比對首次正式部署 `180f7917…` 的網站輸出與預期回滾範圍，再由人工在 `main` 以獨立 PR 反轉封面提交或恢復已驗收的網站樹。Workflow 只接受所選 `main` 的完整當前 SHA，回滾部署應使用新的回滾提交 SHA。部署後核對 Actions、Pages 部署 SHA、根入口、雙語 Reader、歷史來源與封面資源。 [Pages Workflow](https://github.com/Junwu0615/Platform-Genesis/actions/workflows/pages.yml)

Showcase v2 交付正式完成，最終發布與局部增量已人工驗收。結案文件送交最終人工驗收。後續私人面試材料使用最終交接所列三個固定基線。 [最終交接](./session-handover.md#最終正式發布交接)
