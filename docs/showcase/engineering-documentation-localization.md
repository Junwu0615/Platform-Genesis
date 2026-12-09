# Engineering Documentation Localization

## 目標與範圍

將 PED-07 至 PED-12 統一為六份英文原路徑文件及六份 `docs/zh-TW/` 繁中文件，保留原始工程語意、數值、驗收門檻、歷史結果與證據。Localization、三方語意驗收及 PED-08 受控修正均已人工審閱。收尾採用最新人工提交，沿用既有驗收結果。相關裁決見 [Engineering Documentation Review](./engineering-documentation-review.md)，下一階段見 [Session Handover](./session-handover.md#engineering-documentation-localization-收尾交接)。

## Git 基線與階段紀錄

儲存庫為 `Junwu0615/Platform-Genesis`，分支為 `feat/engineering-evidence-showcase`。收尾開始時 HEAD 為 `63d6fbc7828283d3faef75b47f36d5ed8af544ad`，工作樹乾淨。

| 階段 | 提交 SHA | 結果 |
|---|---|---|
| 共同技術內容基線（Source） | `dfc1f664a42c78c54bcebe3de6ab5bf0d549903b` | Localization 前已完成技術校準的六份原始 PED |
| Phase A · Traditional Chinese Localization | `81db15bad7da7f7dbc5cdd8d613e38497bfc03b2` | 新增六份完整繁中 PED，調整相對附件路徑，核對數值、裁決、結構及狀態。原始六份文件於本階段未改動。 |
| Phase B · English Standardization | `fd9a58ffa8ed8c38c589dc869470f14ae501cff5` | 英文原路徑的六份 PED 完成用語標準化。保留技術識別碼、歷史輸出及事實。PED-11 原為英文，僅修正一處流程標籤文法。依修改前的原始 PED 核對保真。 |
| Phase C · Controlled Correction 與人工定稿 | `63d6fbc7828283d3faef75b47f36d5ed8af544ad` | 收錄 PED-08 雙語節點勘誤與三處繁中修正，另有人工排版整理。最終 EN 的 CLI 區塊呈現差異見下方。此提交是十二份雙語工程文件的最終核准基線。 |
| 原始歷史證據 | `f8c07986c4f0f68aa5258c767cac4cb8f3647e8c` | 原始附件與歷史 PED 固定行號 |

## 最終 EN／ZH 文件對照

| PED | 英文 | 繁中 | 最終狀態 |
|---|---|---|---|
| PED-7 | [EN](../Deployment-Delivery-Baseline.md) | [ZH](../zh-TW/Deployment-Delivery-Baseline.md) | 已人工驗收 |
| PED-8 | [EN](../K8s-Resiliency-Availability-Validation.md) | [ZH](../zh-TW/K8s-Resiliency-Availability-Validation.md) | 已人工驗收，見下方 CLI 輸出差異 |
| PED-9 | [EN](../Observability-Platform-Validation.md) | [ZH](../zh-TW/Observability-Platform-Validation.md) | 已人工驗收 |
| PED-10 | [EN](../Vault-Secret-Management-Distribution.md) | [ZH](../zh-TW/Vault-Secret-Management-Distribution.md) | 已人工驗收 |
| PED-11 | [EN](../End-to-End-DevOps-Operating-Model.md) | [ZH](../zh-TW/End-to-End-DevOps-Operating-Model.md) | 已人工驗收 |
| PED-12 | [EN](../GitOps-Deployment-Governance-Validation.md) | [ZH](../zh-TW/GitOps-Deployment-Governance-Validation.md) | 已人工驗收 |

## Phase C 三方語意驗收矩陣

以 Source、EN、ZH 逐篇逐節核對目標、情境、機制、操作、計時起訖、門檻、狀態、已知限制及證據。Phase C 驗收未發現翻譯造成數值、嚴格門檻或歷史狀態變動的 CRITICAL 差異。

| PED | Phase C 結果 | 驗收重點 |
|---|---|---|
| 07 | PASS | 每流程 10 次，平均交付 225 → 105 秒，減少 53.3%。10 → 3 是另計的操作步驟，多節點效益為推估。 |
| 08 | 待裁決，後續已人工驗收 | 6 個 Tier、15 個情境，14 PASS、1 NOT APPLICABLE。保留 OOM 公布 15 秒未達嚴格小於 15 秒、103/103 合計 HTTP 200／302 而無法核對全數 HTTP 200，以及兩項歷史 PASS。局部發現及定稿差異見下節。 |
| 09 | PASS | 同筆 Tempo trace 2.08 秒，注入 span 約 2 秒。40／5／40 秒加總為 85 秒，歷史 2.01 秒／99.8% 仍待同一 Trace ID 的原始 span 補證。 |
| 10 | PASS | 四項 MVP PASS，預設／最大 TTL 2／5 分鐘。區分應用斷線、租約到期與輪詢發現角色消失。 |
| 11 | PASS | 參考營運模式的驗證邊界一致。繁中支援報告連至對應繁中 PED，屬合理差異。 |
| 12 | PASS | 8 PASS、1 PLANNED、3 NOT EVALUATED、1 SKIP。區分修訂版本回退、Git 配置修正、全新叢集初始化與既有叢集配置復原。 |

## PED-08 發現、裁決與保全結果

| 分類與位置 | 發現 | 人工裁決與最終狀態 |
|---|---|---|
| MAJOR · Tier 3／Endpoint Failover 與 Ingress Failover | Phase B 將兩段歷史 CLI 統計的中文欄位改成雙語標籤，103 與 151 次請求及成功率等數值維持原樣。 | 核准逐字還原。局部複驗時，兩段各五行與 Source 逐位元一致。最終人工提交 `63d6fbc` 的 EN L684–688、749–753 仍呈現雙語標籤，因此該提交的兩處內嵌文字未達逐字還原。逐字引用請取 Source L670–674、730–734。 |
| MINOR · Tier 1／Recreate Update／Situation | ZH 的策略欄出現重複賦值。 | 最終 ZH L351 為 `副本數 = 1，部署策略 = Recreate`。 |
| MINOR · Tier 2／Node Drain Recovery／Result | ZH 的單副本描述混入多餘等號。 | 最終 ZH L500 保留 0% 可用性、1 個副本及 7 秒服務中斷。 |
| MINOR · Tier 5／HPA Scale-Out／Metric | ZH 的副本數詞組混入多餘等號。 | 最終 ZH L896 保留從 HPA 取樣發現指標超標，到決定增加副本數的量測終點。 |
| SOURCE DISCREPANCY · Tier 2／Node Failure Recovery | Source 將關閉的 `k3s-agent-3` 也誤列為替代 Pod 所在節點，Phase A 與 B 延續這項記載。原 GIF 的 K9s 畫面可辨識舊 Pod 在 Agent-3 且為 Terminating，替代 Pod 在 Agent-2 且為 Running、READY 1/1。 | EN L607、ZH L596 改列 `k3s-agent-2`，並於 EN L615／ZH L604 記錄原文誤列與證據限制。T+72s 仍為報告的 Pod 重建，T+73s 仍為應用就緒；服務復原門檻嚴格小於 90 秒及歷史 PASS 均保留。GIF 支持節點歸屬，精確時間沿用原始報告。 |

原始 CLI 文字與勘誤證據見 [Endpoint CLI 輸出](https://github.com/Junwu0615/Platform-Genesis/blob/dfc1f664a42c78c54bcebe3de6ab5bf0d549903b/docs/K8s-Resiliency-Availability-Validation.md?plain=1#L670-L674)、[Ingress CLI 輸出](https://github.com/Junwu0615/Platform-Genesis/blob/dfc1f664a42c78c54bcebe3de6ab5bf0d549903b/docs/K8s-Resiliency-Availability-Validation.md?plain=1#L730-L734)、[原始時間線](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986c4f0f68aa5258c767cac4cb8f3647e8c/docs/K8s-Resiliency-Availability-Validation.md?plain=1#L588-L597)及[原始 Node Failure Recovery GIF](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986c4f0f68aa5258c767cac4cb8f3647e8c/assets/gif/Node%20Failure%20Recovery.gif)。

## 原始附件與已知限制

- Phase C 已將 36 個不同原始附件逐位元比對至共同基線及歷史證據 SHA。受控修正時另核對 PED-08 所引用附件。最終人工提交未異動附件、Showcase 或平台實作。
- Phase A／B 已核對相對路徑、交叉引用與固定 SHA 證據定位。Mermaid 完成靜態核對，GitHub 頁面渲染未實測。PED-09、PED-12 的 Google Drive 影片播放狀態未確認。
- 成果來自各 PED 所列環境與受測條件。PED-08 的約 5 秒僅對應 scheduler Lease 接管；三成員 etcd 的健康或選舉時間屬不同觀察。PED-09 維持同 trace 與歷史待補證數值的區別。PED-12 的約 23 分鐘為報告的整體平台就緒，100% GitOps 同步未列 Application 分母；既有叢集配置復原的 T+14 秒 Healthy 與 T+15 秒完成均不涵蓋有狀態資料復原。
- 最終人工提交同時包含五份 PED 的勘誤與排版調整。收尾只做基線與重點保存查核，沿用先前 Phase C 驗收結論。
