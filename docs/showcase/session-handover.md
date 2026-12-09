# Platform Genesis｜Showcase v2 Session Handover

交接日期 2026-12-09（Asia/Taipei）。Showcase v2 已完成人工驗收，Release 暫緩。下一階段是 Engineering Documentation Review 與 Technical Interview Presentation。

## 儲存庫錨點

| 節點 | 提交或分支 | 用途 |
| --- | --- | --- |
| 功能分支 | `feat/engineering-evidence-showcase` | 本次交接所在分支 |
| 交接時 HEAD | `1ff0988eb6cde8cebfbb783773d9080a9efe9f80` | 雙語精選摘要的最新狀態 |
| Refinement 提交 | `be1e93a283605f12820c4e9d6ff44cd654b80db2` | Sticky Navigation、T0、Evidence Reader 與網站識別 |
| Session 002 提交 | `7cd3570a3097f8c1e777fea798856ecb83172770` | v1 凍結、v2 雙語頁與根路由 |
| 原始基線 | `f8c07986c4f0f68aa5258c767cac4cb8f3647e8c` | v1 原始位元組與 PED 固定行號的基準 |

交接前工作樹乾淨，Git index 無 staged 異動。使用者手動提交並確認 Refinement 驗收。Showcase 版本只標識網站展示，平台版本標識沿用原始工程文件。

## 已核准的開發決策與交付

- **Session 001** 完成唯讀盤點並核准 A–D。決策包括 v1 原樣凍結、獨立雙語 v2、根路由版本導向與新增稽核文件。完整基線見 [Session 001 盤點與交接](./session-001-repository-discovery.md)。
- **Session 002** 使用原有 Pages Workflow 與 Build Script。根路由預設進入 v2，`#hero`、`#projects`、`#evolution`、`#architecture`、`#cli` 導向 v1 原段落。v1 頁面、架構圖、播放清單和兩首 MP3 維持原始基線位元組。v2 的英文與繁中內容位於 `site/v2/index.html` 和 `site/v2/zh-TW/index.html`，各自使用 v2 的資源。
- **Refinement** 沿用既有設計，加入 Sticky Navigation、`EN / ZH`、語言切換保留錨點、GitHub 頭像 favicon／Open Graph Image，以及雙語一致的 Footer `Platform Genesis · PC (Junwu0615)`。首屏主打 PED-12 Cluster Bootstrap，以一個案例串起 IaC、K3s、Argo CD、Root Application 同步及服務就緒。PED-08 Leader Re-election 展示另一個尺度的能力，適合在案例內說明入口切換與元件接管。
- **最新呈現** 以 `1ff0988` 為準。兩種語言都是首屏 Cluster Bootstrap、接著 `#summary` 精選摘要、完整工程案例、架構圖及 Footer。精選摘要為 PED-07 `−53.3%`（225 → 105 秒）、PED-08 `≤5 秒`（當次 `kube-scheduler` Lease 接管）、PED-09 `2.01 秒`（單筆 trace）。PED-08 的 `103/103` 與 PED-12 的 `44 秒`仍可從各自案例追溯。T0 在案例以 `★` 顯示，代表展示優先級。
- **原始證據定位** 在兩個初版 GitHub 連結重現過 Markdown Preview 留在頂部、`<details>` 維持折疊的情況。v2 提供 16 個同名雙語區塊，直接開啟 hash 會展開並定位。每篇保留原始 PED，每個區塊保留固定提交的 `?plain=1#L…` 原始行號與可分享的站內網址。現有 PED 內容保留原樣。

## 最新 T0 與原始證據

站內錨點可接在本機預覽的 `/Platform-Genesis/v2/` 或 `/Platform-Genesis/v2/zh-TW/`。原始行號固定到原始基線，供文件審閱及簡報引用。

| PED | 展示選擇及驗證口徑 | 站內錨點 | 原始證據 |
| --- | --- | --- | --- |
| PED-07 | **Deployment Delivery**。每流程 10 次，平均 225 → 105 秒，減少 53.3%。範圍為交付階段，排除編譯、映像建置與推送及 CI 排隊。多節點效益屬推估。 | `#ped-07-delivery-timing` | [Deployment-Delivery-Baseline.md L216-L312](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986c4f0f68aa5258c767cac4cb8f3647e8c/docs/Deployment-Delivery-Baseline.md?plain=1#L216-L312) |
| PED-08 | **Tier 6 · Leader Re-election**。三控制平面節點 homelab。在同一節點同時持有 Keepalived VIP 與 `kube-scheduler` Lease 的情境，報告記錄 Lease `HOLDER` 變更為 5 秒。 | `#ped-08-tier-6-leader-re-election` | [K8s-Resiliency-Availability-Validation.md L1057-L1106](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986c4f0f68aa5258c767cac4cb8f3647e8c/docs/K8s-Resiliency-Availability-Validation.md?plain=1#L1057-L1106) |
| PED-09 | **Metrics & Traces**。FastAPI 模擬延遲下的單筆 Tempo trace 為 2.01 秒，延遲 span 佔 99.8%。 | `#ped-09-alert-trace-recovery` | [Observability-Platform-Validation.md L157-L251](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986c4f0f68aa5258c767cac4cb8f3647e8c/docs/Observability-Platform-Validation.md?plain=1#L157-L251) |
| PED-10 | **Dynamic Credential Lifecycle**。Vault 發行 PostgreSQL 角色，MVP 四項檢查通過。租約配置的 2 分鐘及 5 分鐘分別為預設與上限。 | `#ped-10-credential-lifecycle` | [Vault-Secret-Management-Distribution.md L63-L147](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986c4f0f68aa5258c767cac4cb8f3647e8c/docs/Vault-Secret-Management-Distribution.md?plain=1#L63-L147) |
| PED-11 | 保留完整 **Operating Model**，無 T0。此篇提供參考流程及支援報告，無獨立量測。 | `#ped-11`、`#ped-11-reference-workflow` | [End-to-End-DevOps-Operating-Model.md L16-L88](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986c4f0f68aa5258c767cac4cb8f3647e8c/docs/End-to-End-DevOps-Operating-Model.md?plain=1#L16-L88) · [End-to-End-DevOps-Operating-Model.md L304-L347](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986c4f0f68aa5258c767cac4cb8f3647e8c/docs/End-to-End-DevOps-Operating-Model.md?plain=1#L304-L347) |
| PED-12 | **Tier 3 · Cluster Bootstrap**，首頁主打。報告記錄資源預備 2 分鐘、叢集 bootstrap 7 分鐘、約 23 分鐘至平台就緒（示範 23:02）、GitOps 同步率 100%、11 項預定操作及 0 項非預定人工介入。 | `#ped-12-tier-3-cluster-bootstrap` | [GitOps-Deployment-Governance-Validation.md L719-L803](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986c4f0f68aa5258c767cac4cb8f3647e8c/docs/GitOps-Deployment-Governance-Validation.md?plain=1#L719-L803) |

## 驗收與待補證據

- 初版 Session 002 的本機 Chromium 以原組裝流程測得 9 項 PASS、1 項 FAIL。既有 `#cli` 能到達 v1 的正確網址與元素，但原始頁面架構圖延遲載入後，該元素在 1440 × 1000 視窗可落至約 1030 px。凍結規範仍適用，任何 v1 相容性修正另行核准。
- Refinement 交付時本機 Chromium 6 項 PASS，涵蓋桌面與 390／320 px 行動寬度的固定導覽、單一主打成果、16 個情境定位及雙語對等、行動語言切換、favicon／社群 metadata／Footer，以及根路由與 v1 smoke check。這是當時交付版本的測試結果。交接時以 Git 與原始碼核對最新提交的雙語摘要及 T0；未重跑其瀏覽器矩陣。公開部署、社群爬蟲、其他瀏覽器、實體行動裝置及 YouTube 實際串流均列為 NOT EVALUATED。
- **PED-08** 將 VRRP MASTER、VIP ownership、`kube-scheduler` Lease 與 datastore leader 分別描述。報告另記載 VIP 次秒切換及該次 `kubectl` 輪詢未見中斷。未單獨計時 datastore leader 或 `kube-controller-manager`。同次歷史 datastore 的 K3s 版本、bootstrap flags、節點角色或日誌待查。原始更新情境使用 `Recreate`。
- **PED-09** 的歷史執行 SHA 尚待對照。現行參考程式觀察到非同步延遲 span，簡報以受控「模擬延遲」描述。**PED-10** 的主動斷線、到期回收、持續稽核與合規主張各有不同證據門檻。詳見 [Engineering Evidence Audit](./engineering-evidence-audit.md)。
- **PED-12** 將乾淨環境 Cluster Bootstrap、既有叢集的 GitOps Configuration Recovery 與 Stateful Data Recovery 分開。Configuration Recovery 中應用於 T+14 秒達 Healthy，時間線於 T+15 秒標示完成。資料完整性、資料庫與 PVC 還原、跨叢集晉升、正式核准及 auditability 仍有驗證缺口。 [GitOps-Deployment-Governance-Validation.md L812-L931](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986c4f0f68aa5258c767cac4cb8f3647e8c/docs/GitOps-Deployment-Governance-Validation.md?plain=1#L812-L931) · [GitOps-Deployment-Governance-Validation.md L1508-L1627](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986c4f0f68aa5258c767cac4cb8f3647e8c/docs/GitOps-Deployment-Governance-Validation.md?plain=1#L1508-L1627)

## 下一個 Session

1. **恢復上下文。** 執行 `git status --short --branch` 與 `git log -4 --oneline`，確認當前分支、HEAD 與使用者變更。依序讀本文件、[Session 001 盤點與交接](./session-001-repository-discovery.md)、[Engineering Evidence Audit](./engineering-evidence-audit.md)，再循上表開啟固定 PED 段落。可用 `git show 1ff0988eb6cde8cebfbb783773d9080a9efe9f80` 查看摘要調整內容。
2. **Engineering Documentation Review。** 對照摘要、六篇 PED、當次證據與實作參考。逐項記錄原始位置、主張、證據類型、測試環境、量測起訖、限制與待補證據。優先查核 PED-08 歷史 datastore、PED-09 當次程式版本及 PED-12 三種復原範圍；實作或設定佐證可循 [PG-Infrastructure](https://github.com/Junwu0615/PG-Infrastructure) 與 [PG-APP-Core](https://github.com/Junwu0615/PG-APP-Core) 尋找同次版本。以新增文件保存審閱結果。
3. **Technical Interview Presentation。** 以 PED-12 Bootstrap 說明整體平台能力，再選 PED-08 談雙層接管與量測，或以 PED-09 談 HTTP 200 下的診斷。每個故事交代問題、工程決策、測試條件、結果、取捨及未驗證範圍。從上表保留可追溯來源。若要預覽展示，可在 WSL 從儲存庫根目錄執行下列指令，開啟 `http://127.0.0.1:8000/Platform-Genesis/v2/`。

```bash
preview="$(mktemp -d)"
bash scripts/build-pages.sh "$preview/Platform-Genesis"
python3 -m http.server 8000 --bind 127.0.0.1 --directory "$preview"
```

後續沿用既有工程文件的 append-only 保全及 v1 位元組凍結。審核資訊使用繁體中文，保留技術專有名詞與原文證據。Release 目前暫緩，任何 Commit、Push、Merge、部署或 Pages 設定異動均保留獨立核准。
