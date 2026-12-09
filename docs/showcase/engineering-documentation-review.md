# Platform Genesis 工程文件技術審查

**建議優先裁決 PED-08 的 datastore 與驗收門檻、PED-09 的首頁量化主張，以及 PED-10 的憑證回收敘述。** 這三篇都有可辨識當次行為的原始附件。其中幾項結論可以比前次交接更明確，有幾項則應縮小公開表述。

最重要的工程證據有四筆。

- **PED-08 的歷史叢集已有 etcd 證據。** Leader Re-election GIF 的 K9s 畫面顯示 `v1.35.5+k3s1`，三台 server 的角色均為 `control-plane,etcd`；同時期 bootstrap 配置含 `--cluster-init`。原文把這個叢集描述成 embedded dqlite，應予更正。這些證據仍不足以辨識當時的 etcd leader 或量出 Raft 選舉時間。[當次 GIF](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986/assets/gif/Leader%20Re-election-00.gif) · [歷史 bootstrap](https://github.com/Junwu0615/PG-Infrastructure/blob/b31c3f1/infra/k3s_migration/bootstrap/ansible/playbooks/deploy_k3s.yml#L74)
- **PED-09 的首頁數字與所引 Tempo 畫面不一致。** 畫面右側為 `POST /orders/` **2.08 s**，其中 `fault_injection_delay` 顯示 **2 s**，`INSERT` 與 `SELECT` 分別為 **236.08 µs、117.39 µs**。另一張請求表確有約 2.01 s 的紀錄，但可見的 Trace ID 與這張 Tempo 畫面不同。現有附件支持「找到造成約兩秒延遲的 span」，不足以把 **2.01 s、99.8%、SQLite I/O 阻塞**歸給同一筆 trace。[Tempo 原圖](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986/assets/png/alerting-phase3_01.png) · [請求表原圖](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986/assets/png/alerting-phase3_00.png)
- **PED-10 的 GIF 直接區分了斷線與回收。** 最後一輪約於 `00:05:10` 釋放連線，同一角色在 `00:07:08` 仍可見，`00:07:09` 的輪詢才顯示已無符合角色。這支持短租約實驗，也足以排除「這次斷線即刪除角色」的解讀。[Vault 原始 GIF](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986/assets/gif/Dynamic-Secret-Injection.gif)
- **PED-12 的 rollback 附件保存了關鍵設定。** 畫面明示 `Auto sync is not enabled`，`main` 為 `ed42f43`，最近一次成功同步到 `c8dcfa6`，Application 顯示 `OutOfSync`。這支持回到歷史 revision 的操作，不能直接算作已在 Git 建立 revert commit。同一報告的 namespace 案例則有 `Auto sync is enabled` 的畫面，兩個情境應分開敘述。[Rollback GIF](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986/assets/gif/Rollback.gif) · [Configuration Recovery GIF](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986/assets/gif/GitOps%20Configuration%20Recovery.gif)

## A. Executive Audit Summary

工作基線為 `a58b0c32219a048a546e262d5c1d2d9a5e5c8dff`。已讀六篇指定 PED 全文，並核對三篇 showcase 稽核及交接文件、英繁兩版展示、相關歷史程式與配置。另盤點 **10 份**周邊 Markdown，即根 `README.md` 加 `docs/` 下其餘九篇工程文件；周邊文件採與本案有關的重大主張篩查。以下原始 PED 連結固定於 `f8c07986`，其內容與本次 HEAD 一致。

| 文件 | 本次覆蓋範圍 |
|---|---|
| PED-07 | Pipeline 與 GitOps 流程、實驗條件、單次交付分項、節點推估、操作清單、風險與能力比較、最終統計 |
| PED-08 | 六個 Tier 全部 15 項。工作負載 5、節點 2、流量 2、儲存 2、HPA 2、控制平面 2 |
| PED-09 | 情境與時序圖、Phase 1–4、告警規則畫面、請求與 trace 畫面、恢復證據、分段統計 |
| PED-10 | 請求與監控兩階段、角色 SQL、租約、生命週期 GIF、四項 MVP 驗收 |
| PED-11 | 架構總覽、分支至上線流程、治理與安全、工具鏈、能力清單、五個支援報告引用與結論 |
| PED-12 | 五個 Tier 全部 13 個矩陣項目。狀態調和 2、發布 4、平台恢復 2、儲存庫治理 2、營運治理 3，含重疊略過項 |

**Finding 共 28 項**，以 B 節每個 ID 計一次。

| CRITICAL | MAJOR | MINOR | NEEDS EVIDENCE | PASS |
|---:|---:|---:|---:|---:|
| 3 | 17 | 2 | 4 | 2 |

**整體判斷。** 作為單一 homelab 的案例集，已有可追溯的部署時間、狀態變更、請求計數、trace、角色輪詢與配置恢復紀錄。風險最高的地方是把不同層級的觀察合成一個保證，例如把 scheduler Lease 變更當作整個控制平面零中斷、把請求表與另一筆 trace 的數值相乘除、把 Application Healthy 當作資料恢復。公開展示宜保留具體的實驗成果，同時說清楚觀察對象與計時終點。

本次是**文件及歷史證據審查**。未重跑實驗，未逐幀重計所有 GIF，亦未將外部影片片長獨立認證為實驗耗時。以下「已確認」指該項判斷可由列出的來源支持；原報告的 `PASS`、新審查的 `PASS` 與重新執行測試是三件不同的事。

## B. Detailed Technical Findings

以下每組標題指定 **Evidence ID、File Path** 與固定版本來源，適用於組內每項 Finding。原文欄列出所裁決的完整句子、欄位或表格列；相鄰的實驗數據與既有狀態保留。每項末欄依序記載 **Showcase Impact／Interview Impact**。

### PED-07 · `docs/Deployment-Delivery-Baseline.md`

[原始文件與量測表](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986/docs/Deployment-Delivery-Baseline.md?plain=1#L216-L440)

| ID／分級／位置／證據狀態 | Original Statement | Technical Analysis、Supporting Evidence 與 Revision Rationale | Proposed Revision | Showcase／面試 |
|---|---|---|---|---|
| 07-01 · **PASS** · B、Final Statistics L289–312、434 · 已確認算術 | `Measured Deployment` / `Time Reduction` — `53.3%` / `( 225 sec → 105 sec )` | 表中人工分項合計 225，GitOps 分項合計 105。以人工為基準，`120/225 = 53.33%`。L227–233 排除編譯、建置、推送、排隊；步驟表另含 build 與 push，兩種降幅有不同分母。 | “In this six-node homelab, reported mean delivery time from deployment change ready to application ready fell from 225 s to 105 s across 10 runs per workflow, a 53.3% reduction. The separate operator-task inventory fell from 10 to 3 marked tasks, a 70% reduction.” | v2 數字可保留。面試應能說出兩個分母，並說明沒有量 commit-to-production lead time。 |
| 07-02 · **NEEDS EVIDENCE** · Experimental Conditions L252–266、289–312 · 部分確認 | `• Result             : Average value reported` | 有六節點、單副本、296 MB、各十次及分項彙總。原表無二十筆逐次時間、散布、取樣次序或 Ready 的實作判據；表內還計入功能驗證與 service recovery。無法從平均值判定兩流程的尾端表現或統計顯著性。 | “The report gives arithmetic means for 10 executions per workflow. The published table includes health verification, functional verification and service recovery. Individual observations, timing instrumentation and dispersion are unavailable in this report.” | v2 用 `reported mean`。面試追問為「計時器在哪裡停，最慢一次是多少？」 |
| 07-03 · **MAJOR** · Scaling L321–341、440 · 已確認 | `\| Multi-node Deployment<br>Efficiency Improvement \| Linear → Near-constant \|` | 表格把人工 `3.75 min × N`、GitOps 固定 `1.75 min` 代入 1 至 72 節點，明列排除並行最佳化。這是操作模型；controller 排程、image pull、rollout、readiness 仍耗時。 | “Projected operator effort assumes serial manual work of 3.75 min per node and one 1.75 min GitOps workflow per change. Multi-node rollout duration and scaling complexity were not measured.” | v2 已標為推估，可保留。面試應區分一次提交與所有副本 Ready。 |
| 07-04 · **MAJOR** · Industry Comparison L396–403、Capabilities L415–422 · 已確認 | `\| Audit Trail \| Partial \| Partial \| Complete \|` | SSH 是操作途徑，CI/CD 是流程，GitOps 是交付模式。本案只量人工流程和特定 GitOps 流程，沒有第三組 CI push 實驗。Git commit 可追宣告變更；完整稽核仍需身分、核准、實際套用、叢集旁路操作及保留政策。PED-12 將 auditability 列未評估。 | `\| Audit evidence in this comparison \| Host-side evidence depends on logging \| Pipeline evidence depends on identity and retention settings \| Git revisions and Argo CD history provide partial deployment traceability. End-to-end audit coverage was not evaluated. \|` | v2 勿將治理列為測得效益。面試追問為「誰可以跳過 Git 直接改叢集？」 |

### PED-08 · `docs/K8s-Resiliency-Availability-Validation.md`

[工作負載與節點](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986/docs/K8s-Resiliency-Availability-Validation.md?plain=1#L144-L619) · [流量、儲存與 HPA](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986/docs/K8s-Resiliency-Availability-Validation.md?plain=1#L619-L971) · [控制平面與總表](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986/docs/K8s-Resiliency-Availability-Validation.md?plain=1#L983-L1237)

| ID／分級／位置／證據狀態 | Original Statement | Technical Analysis、Supporting Evidence 與 Revision Rationale | Proposed Revision | Showcase／面試 |
|---|---|---|---|---|
| 08-01 · **CRITICAL** · Tier 6 L990–998、1028、1062–1066、1141 · 已確認文件誤稱 | `• 3 Control Plane Nodes ( k3s-master-0, 1, 2 ) \| Embedded dqlite HA Mode` | 同次 GIF 直接顯示三台 `control-plane,etcd` 與 K3s 版本，歷史配置及 K3s 文件相符。三投票成員容忍一個成員故障的前提是其餘兩者可互通並完成共識。僅觀察兩台主機存活或 `get nodes` 成功，無法保證磁碟、寫入與共識健康。[當次畫面](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986/assets/gif/Leader%20Re-election-00.gif) · [K3s embedded etcd](https://docs.k3s.io/datastore/ha-embedded) | “The recording shows K3s v1.35.5+k3s1 with three server nodes labeled control-plane and etcd. Historical bootstrap configuration also specifies cluster initialization. A three-voter etcd cluster requires two communicating voters for quorum. This exercise observed Kubernetes API access and component Lease ownership.” | v2 本文可維持元件層口徑；Audit 與 Handover 應更新查核狀態。面試追問為「三台機器活兩台，為什麼寫入仍可能失敗？」 |
| 08-02 · **NEEDS EVIDENCE** · Leader Re-election L1084–1103、1201–1202 · 部分確認 | `• ⭐ Lease Failover Latency .......... 5 sec ( 遠低於預設超時臨界點 )` | GIF 可辨識 `kube-scheduler` holder 從 master-0 到 master-2；沒有與斷電共用時鐘的 5 秒起訖、controller-manager Lease、etcd leader 或新 Pod 成功排程的時間。GIF 後段另有兩台 VM 關閉及 VIP 連線被拒；不能把雙故障畫面歸到第一次單機失效，也不能概括全段零中斷。VIP 次秒切換亦缺獨立計時。[當次 GIF](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986/assets/gif/Leader%20Re-election-00.gif) · [Kubernetes Leases](https://kubernetes.io/docs/concepts/architecture/leases/) | 「同一節點失效後，watch 畫面可見 kube-scheduler 的 Lease holder 變更。報告記錄此段約 5 秒。VIP 所有權、API 探測、scheduler Lease、controller-manager Lease 與 etcd leader 為不同觀察項目；本次未分別計時後兩者。」 | 雙語摘要 `≤5` 改為「約 5 秒，原報告觀察」。面試應分別解釋 VRRP MASTER、VIP owner、元件 Lease 與 Raft leader。 |
| 08-03 · **MAJOR** · OOMKill L225–236、1156 · 已確認門檻衝突 | `• Total Recovery Time < 15 sec`；`• ⭐ Total Recovery Time ....... 15 sec` | 依公布精度，15 不滿足嚴格小於 15。L232 又明載觸發延遲未精測。容器重啟成功與時間門檻是兩個判定；exit 137 亦須搭配 `OOMKilled` reason。 | “Historical status: PASS. Automatic restart was reported. The published recovery time is 15 s against a strict target of less than 15 s. The timing criterion remains unresolved at the published precision.” | v2「14/15」應稱原報告標記，提及門檻例外。面試追問為「剛好 15 秒如何通過？」原狀態待人工裁決。 |
| 08-04 · **MAJOR** · Endpoint Failover L627–672 · 已確認 | `• 整個刪除與重建過程中, 持續噴射的 curl 請求 100% 回報 HTTP 200,` `不允許出現任何一筆 502 Bad Gateway 或 503 Service Unavailable` | 腳本與 GIF 把 200、302 合計，無個別計數。流量帶 Host header 指向 Ingress 位址，並非獨立的 ClusterIP 探針。每次 curl 完才 sleep 50 ms，20/s 是名目上限。103/103 支持該視窗的取樣結果；無法換算連續零停機，也無法認證「全部 200」。[計數畫面](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986/assets/gif/Endpoint%20Failover.gif) | 「雙副本 registry 移除一個 Pod 期間，經 Ingress 入口送出的 103 次探測均回傳 HTTP 200 或 302。兩種狀態碼未分列；原訂全數 HTTP 200 的門檻待確認。報告另記錄舊 Endpoint 約 4 秒後消失。」 | v2 已保留 200/302；增加入口層級與原門檻差異。面試追問為「302 是否證明 registry 業務操作成功？」 |
| 08-05 · **MINOR** · Tier 1 L338、350、1158、1189 · 已確認 | `✔ Rolling Update    ( Recreate Deployment Strategy ) ................. [ PASS ]` | 這裡已明載單副本、`strategy: Recreate`。名稱會讓人誤以為測了 RollingUpdate 的新舊副本重疊及 `maxUnavailable`。 | “Deployment update using Recreate — one replica, with 5 s of reported downtime. Historical status: PASS.” | v2 已採 Recreate。面試應區分這項與雙副本 registry rollout。 |
| 08-06 · **MAJOR** · Scale-In L938–964 · 已確認 | `1. HPA 的防震盪窗口 ( Cooldown Period ) 在 Recreate 策略下會失效` | HPA 對 scale 子資源作建議；Deployment 的更新策略控制 Pod template 換版。只改 HPA threshold 不必然觸發 Deployment rollout。同步時若另改 template 或副本數，2→1 的原因就無法由最後一個數字判斷。[HPA 機制](https://kubernetes.io/docs/concepts/workloads/autoscaling/horizontal-pod-autoscale/) | 「同步後觀察到副本從 2 回到 1。這次操作未隔離 HPA 縮容、GitOps 對副本數的寫入及 Deployment 更新，因此未量得 stabilization window，保留 NOT APPLICABLE。Singleton 是否啟用 HPA 取決於工作負載能否安全並行。」 | v2 維持 N/A，Audit 勿稱通用不相容。面試追問為「當時是哪個 controller 寫了 replicas？」 |
| 08-07 · **MAJOR** · StatefulSet L806–845 · 已確認 | `• ⭐ Data Integrity ........... 無損` | 同一節點 local-path 上重建 `-0`，事後讀回 marker。RWO 表示單節點讀寫掛載，不能作為單 Pod 排他鎖或跨節點可攜性的證據。Pod 重建通常重用仍綁定 PV 的 PVC。marker 存在不足以證明資料庫交易一致性。 | 「原節點上重建同 ordinal 的 Pod 後，可讀回同一 PVC 上的測試檔案。報告記錄 Ready 約 20 秒。此項驗證身分與指定檔案持續存在；節點永久遺失、跨節點卷接管與資料庫交易完整性另待驗證。」 | v2 可保留 persistence 案例。面試追問為「若遺失 local-path 所在節點，資料從哪裡回來？」 |

### PED-09 · `docs/Observability-Platform-Validation.md`

[原始文件、Phase 1–4 與時間表](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986/docs/Observability-Platform-Validation.md?plain=1#L5-L266)

| ID／分級／位置／證據狀態 | Original Statement | Technical Analysis、Supporting Evidence 與 Revision Rationale | Proposed Revision | Showcase／面試 |
|---|---|---|---|---|
| 09-01 · **CRITICAL** · Phase 2 L165–171；時序圖 L54–58、245–246 · 已確認 | `• 運作行為：模擬高負載或下游服務阻塞導致的 E2E 請求超時，觸發 Prometheus 告警規則 ( PromQL/LogQL alert rules )。` | 原圖為 Grafana Alerting，資料源標為 **Loki**，LogQL 在 30 秒視窗查找 `latency_alert`，畫面顯示每 10 秒評估，通知送 Telegram。請求表為慢速 HTTP 200。Prometheus 可以提供指標，但這條告警不是 Prometheus 執行 LogQL，Alertmanager 也不是這條查詢的評估器。[告警規則原圖](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986/assets/png/alerting-phase2_01.png) · [Prometheus 告警架構](https://prometheus.io/docs/alerting/latest/overview/) | 「注入延遲後，慢請求仍可回傳 HTTP 200。截圖中的 Grafana 告警規則每 10 秒查詢 Loki，以 30 秒視窗搜尋 `latency_alert` 日誌，再經設定的通知路徑送至 Telegram。Prometheus 指標供趨勢診斷使用。」 | v2 與 Audit 應核正告警執行者。面試追問為「哪個元件跑 LogQL，哪個元件傳通知？」 |
| 09-02 · **MAJOR** · Phase 3 L209–215 · 已確認引用畫面不符，另一筆 trace 待證 | `• 診斷發現：單筆請求的端到端 ( E2E ) 耗時精確定位為 2.01s。其中，核心商務邏輯內部的特定執行緒（已被 OpenTelemetry Instrument 標註之延遲函式）佔據了 99.8% 的時間耗費。` | 所附 Tempo 對照為正常 24.85 ms、延遲 2.08 s、延遲 span 2 s。另一張有約 2,009 ms 的請求，但 Trace ID 不同。畫面標籤已捨入，亦不宜用它們生成新的精確百分比。span elapsed time 不等同執行緒 CPU 使用時間。[Tempo](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986/assets/png/alerting-phase3_01.png) · [請求表](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986/assets/png/alerting-phase3_00.png) | 「所附 Tempo 畫面中，延遲請求的 root span 顯示 2.08 秒，`fault_injection_delay` 顯示 2 秒；同筆 SQL spans 為微秒級。另一張請求表記錄約 2.01 秒的請求。原報告所列 99.8% 待補同一 Trace ID 的未捨入 span 時間。」 | **需同步雙語摘要、T0、案例與 Evidence Reader。** 面試追問為「請在同一 Trace ID 上指出分子與分母。」 |
| 09-03 · **NEEDS EVIDENCE** · Objective L14–26、Phase 2 L168 · 部分確認 | `• 影響對象: FastAPI 應用程式所掛載之資料庫實體與資料處理執行緒` | 早期 `b51f8f1` 有 `time.sleep()`；截圖日期附近的 `cc411de` 有 `await asyncio.sleep()` 與同名 span。非同步等待會延長該請求經過時間，並不等同 block 執行緒。兩版都不能單憑程式存在證明壓慢磁碟；當次 app SHA 未對上。截圖直接支持人工 delay span 的定位。[早期程式](https://github.com/Junwu0615/PG-APP-Core/blob/b51f8f1/src/scripts/observational_simulation/api.py#L80) · [同期候選程式](https://github.com/Junwu0615/PG-APP-Core/blob/cc411de/src/scripts/observational_simulation/api.py#L255-L260) | 「本次以管理端點注入應用層延遲，模擬下游變慢時的觀測與診斷。Tempo 畫面將主要等待定位到 `fault_injection_delay`。當次執行版本及底層磁碟 I/O 行為未由此實驗確認。」 | v2 的「模擬延遲」可保留。面試應能解釋 event loop、blocking sleep、SQL span 與真實儲存延遲。 |
| 09-04 · **MAJOR** · Phase 2 L185–191、Phase 4 L235–246 · 部分確認 | `• 指標觀測：即時延遲熱圖密度顯著發生位移（由高延遲區間的淺色，快速回歸至低延遲區間的深色密集區），代表系統吞吐量已完全恢復。` | 請求表支持 HTTP 200 與約 2,000 ms 個例；百分位數需查詢式、時間窗、bucket 或原始分布。熱圖顏色不足以量 throughput，圖例甚至將延遲或無流量列在一起。解除注入由操作者呼叫 API。日誌 Trace ID 可以連到 Tempo，metrics 的時窗關聯不等同每筆 metric 自帶該 Trace ID。[請求樣本](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986/assets/png/alerting-phase2_02.png) · [恢復畫面](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986/assets/png/alerting-phase4_00.png) | 「操作者解除延遲注入後，熱圖分布改變，並收到告警解除通知。請求表可見 HTTP 200 的慢請求；P95/P99 是報告記載的趨勢值。重算百分位數與確認吞吐量恢復，分別需要原查詢與同窗 requests/s。」 | v2 將 percentile 標為報告值，避免當作獨立驗證。面試追問為「單筆請求、P99 與 RPS 各用什麼資料計算？」 |
| 09-05 · **MAJOR** · Final Statistics L263–266 · 已確認 | `\| *Total* \| *TTR* \| *Total Time to Resolution<br>( 全鏈路終止異常時間總計 )* \| *85 sec* \|` | 40+5+40=85。第一段止於發通知，第二段始於收到通知，第三段始於執行修復，端點未必連續。未附重複事件，不能用 MTTD/MTTI/MTTR 的「mean」意義。Firing、Resolved 截圖也不構成共同事件時間線。 | “In this demonstration, the reported intervals were 40 s from injection to notification, 5 s from alert receipt to trace identification, and 40 s from manual fault removal to dashboard convergence. Their sum is 85 s. A continuous incident timeline and repeated-run means were not recorded.” | v2 可保留三段，85 秒稱「分段加總」。面試追問為「收到通知到操作、定位到修復之間算在哪一段？」 |

### PED-10 · `docs/Vault-Secret-Management-Distribution.md`

[原始配置、角色查詢與四步驗收](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986/docs/Vault-Secret-Management-Distribution.md?plain=1#L14-L147)

| ID／分級／位置／證據狀態 | Original Statement | Technical Analysis、Supporting Evidence 與 Revision Rationale | Proposed Revision | Showcase／面試 |
|---|---|---|---|---|
| 10-01 · **CRITICAL** · Mechanism L15–18、27、Result L120–123、147 · 已確認 | `任務結束後主動斷線或等待 TTL 到期，Vault 自動執行回收與刪除。` | 原 GIF 在斷線後近兩分鐘仍看得見同一角色。SQL 設 `VALID UNTIL 'infinity'`；2m/5m 是 Vault 預設／最大租約。可續租的 lease 須實際請求並獲准才延長。到期或顯式撤銷會啟動回收；該次沒有續租或顯式 revoke 紀錄。監控能看到角色消失，不能單靠輪詢認證是哪一條 SQL 或精確的刪除瞬間。[實驗 GIF](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986/assets/gif/Dynamic-Secret-Injection.gif) · [Vault lease 語意](https://developer.hashicorp.com/vault/docs/concepts/lease) | 「測試程式取得具 Vault lease 的動態角色，登入、查詢後關閉連線。監控在斷線後仍看見該角色，約在預設 2 分鐘租約屆滿時觀察到角色消失。PostgreSQL 密碼有效期限配置為 `infinity`；本次未測續租或顯式撤銷。」 | v2 保留四項原始 PASS，將觀察與觸發原因分開。面試追問為「Vault 無法連上資料庫時，哪一層仍會拒絕新登入？」 |
| 10-02 · **MAJOR** · Objective L8–10、28–29、Phase 2 L123 · 已確認 | `- 確保無任何長期殘留帳號，達成零信任動態防護目標` | 配置授權 `SELECT ON ALL TABLES IN SCHEMA public`；是否為最小權限取決於工作負載需求。腳本以 `SELECT current_user` 驗證身分，監控只輪詢 `v-token-%`。取證支持 Request、Connect、角色出現、角色消失；未做越權負測、全庫長期清查或持續稽核。範例管理連線另指定 `sslmode=disable`，不足以推論生產安全性。[Requester](https://github.com/Junwu0615/PG-APP-Core/blob/a9a12a8/src/scripts/security_simulation/request_secret.py#L90) · [Monitor](https://github.com/Junwu0615/PG-APP-Core/blob/a9a12a8/src/scripts/security_simulation/monitor_roles.py#L58) | 「本 MVP 觀察到受測角色依請求建立、完成登入查詢，並在後續輪詢中消失。角色具有配置指定的 public schema 既有資料表讀取權限。工作負載最小權限、長期孤兒帳號比例、傳輸安全與組織合規性需另行驗證。」 | v2 使用 dynamic credential lifecycle。面試應區分 JIT 發行、授權範圍、連線加密與持久 audit log。 |

### PED-11 · `docs/End-to-End-DevOps-Operating-Model.md`

[架構流程、Implemented Capabilities 與引用](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986/docs/End-to-End-DevOps-Operating-Model.md?plain=1#L16-L347)

| ID／分級／位置／證據狀態 | Original Statement | Technical Analysis、Supporting Evidence 與 Revision Rationale | Proposed Revision | Showcase／面試 |
|---|---|---|---|---|
| 11-01 · **MAJOR** · Implemented Capabilities L260–276；Overview L45–69 · 已確認 | `• Environment Promotion` | 此項列於「已實作」，圖中有兩個 Promotion Approval。PED-12 L674–703、1553–1556 卻列實際 promotion、approval、auditability 未評估。PED-10 的腳本取密也無法直接證明圖上每個部署都在 startup 前自動注入。 | “Environment promotion and approval are stages in the reference operating model. The repository demonstrates environment-specific configuration. A release traversing TEST, STAGE and PROD with enforced approvals and an auditable deployment record has not been demonstrated here.” | v2 維持 reference model，無 T0。面試追問為「能否用同一 artifact digest、MR、pipeline 與 deployment ID 串起整條鏈？」 |
| 11-02 · **MAJOR** · Supporting Validation Reports L312–317 · 已確認 | `Drift detection, reconciliation, rollback, and promotion validation.` | 前三項有指定情境，promotion 明列未評估。引用 `main` 還會隨時間改變。應保留能追到固定報告的精確描述；Vault 支援範圍亦應寫成腳本層驗證。 | “Drift detection, reconciliation, revision rollback, configuration recovery and repository-level environment separation. Cross-environment promotion was not evaluated.” Vault 引用說明可用 “Script-based credential issuance, PostgreSQL login and subsequent role disappearance.” | v2 已揭露治理缺口。面試追問為「哪篇報告實際通過 promotion？」 |

### PED-12 · `docs/GitOps-Deployment-Governance-Validation.md`

[發布與 Bootstrap](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986/docs/GitOps-Deployment-Governance-Validation.md?plain=1#L335-L803) · [配置恢復與治理](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986/docs/GitOps-Deployment-Governance-Validation.md?plain=1#L812-L1131) · [最終矩陣](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986/docs/GitOps-Deployment-Governance-Validation.md?plain=1#L1508-L1627)

| ID／分級／位置／證據狀態 | Original Statement | Technical Analysis、Supporting Evidence 與 Revision Rationale | Proposed Revision | Showcase／面試 |
|---|---|---|---|---|
| 12-01 · **MAJOR** · Tier 2 L365–369、410–419、1566 · 已確認 | `• Git Commit Rollback Completion Time ................. 8 sec  ( Recovery at T+8s )` | 附件顯示手動 history rollback、auto-sync 關閉，`main` 與同步版本不同。時間線在 T+3 才觸發 rollback，T+8 是從壞版本開始到恢復；按原時間線，觸發到恢復約 5 秒。映像中的 SHA 在本機 PG-Infrastructure 無對應 Git 物件，不能補出歷史 Git revert。[當次畫面](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986/assets/gif/Rollback.gif) · [Argo CD 自動同步與 rollback](https://argo-cd.readthedocs.io/en/stable/user-guide/auto_sync/) | “The report records recovery at T+8 s after the invalid release, with rollback initiated at T+3 s. The recording shows an Argo CD history rollback to an earlier revision with auto-sync disabled. A revert commit on the tracked branch was not established.” | 若引用 8 秒，說明計時起點；PED-07/11 的 rollback 模型也須區分。面試追問為「重新啟用同步後會部署哪個 revision？」 |
| 12-02 · **MAJOR** · Tier 2 L474–496 · 已確認 | `• 實測證實變更期間存在暫時性可用性中斷，但系統具備高度宣告式自癒能力` | 操作者先將錯誤 host 寫入 Git，後來再提交修正。Argo CD 對兩版都能正確同步。這次恢復依賴人修正 desired state。另案 live replica drift 才是相同 Git revision 下的 self-heal。Prune 又是刪除 Git 已移除的受管資源。[Argo CD Auto Sync、Prune、Self-Heal](https://argo-cd.readthedocs.io/en/stable/user-guide/auto_sync/) | 「錯誤 Ingress host 隨 Git 同步生效。操作者提交正確 host 後，Argo CD 套用修正，報告記錄約 20 秒恢復；完整探測窗有 286/659 次失敗。此情境驗證提交修正後的調和。」 | v2 保留 20 秒及失敗分母，一併說明人工修正。面試追問為「Git 本身寫錯，controller 如何知道？」 |
| 12-03 · **MAJOR** · Tier 3 L890–906、1579 · 已確認 | `• Total Namespace Disaster Recovery Time (RTO) ........ 14 sec ( Healthy at T+14s )` | 既有叢集內刪 namespace，T+2 偵測、T+8 重建資源、T+14 Healthy、T+15 標示完成。這些都是觀察時間。資料未做還原或完整性檢查，亦無先定業務 RTO 可供認證。[案例附件](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986/assets/gif/GitOps%20Configuration%20Recovery.gif) | “After deletion of the managed namespace in the existing cluster, drift was reported at T+2 s, resource re-creation at T+8 s, application health at T+14 s, and scenario completion at T+15 s. These timings cover declarative configuration recovery. Database, PV/PVC and transaction recovery were not evaluated.” | v2 與 Handover 已區分配置恢復，保留。面試追問為「即使 Application Healthy，如何證明資料回到事故前？」 |
| 12-04 · **NEEDS EVIDENCE** · Bootstrap L742–792 · 部分確認 | `• GitOps Synchronization Success Rate ........ 100%` | 報告列出 2、7、23 分鐘、11 項預期操作、0 項非預期介入，影片欄標 23:02。未列本次預期 Application 的逐項清單、分子分母、重跑次數或精確共用時鐘。影片片長與平台 ready 計時需各自標示。 | “In the recorded clean-environment bootstrap, the report lists 2 min for resource preparation, 7 min for cluster bootstrap and approximately 23 min to platform readiness. It records 11 expected actions, zero unplanned interventions and successful synchronization of all expected applications. The application count and repeat-run distribution are unavailable.” | 保留首頁主打。面試追問為「哪些動作是預期人工操作，100% 分母是什麼？」 |
| 12-05 · **MAJOR** · Tier 4 L1014–1028、1114–1128 · 已確認 | `• Environment Isolation Capability ... ✅` | 本案證明 TEST values 變動未改 STAGE/PROD values。Helm 負責渲染，ApplicationSet 生成 Applications。歷史 `pg-apps` AppProject 限制來源 repo，但允許叢集內 `namespace: '*'` 與所有 cluster resource kinds。租戶隔離還需目的地、資源、身分及 Kubernetes RBAC 等邊界與拒絕測試。[候選歷史 AppProject](https://github.com/Junwu0615/PG-Infrastructure/blob/3408c0d/infra/k3s_migration/infra-live/argocd/projects/pg-apps.yaml) | “Repository-level environment configuration separation was observed for the tested change. TEST values changed while STAGE and PROD values remained unchanged. Runtime tenant isolation, cross-namespace access denial and multi-cluster promotion were not evaluated.” | 雙語使用「環境配置分離」。面試追問為「哪一條政策實際阻止 TEST 部署到另一個 namespace？」 |
| 12-06 · **PASS** · Final Statistics L1520–1556 · 已確認盤點 | `• 8 / 13 validation scenarios passed.` | 按狀態逐項重算為 8 PASS、1 PLANNED、3 NOT EVALUATED、1 SKIP，共 13。PASS 中包含環境檔及目錄架構審查；Drift Detection 與 Auto Heal 可共用一段示範，因此不宜稱八次獨立故障實驗。 | “The 13 listed items comprise 8 recorded passes, 1 planned item, 3 not evaluated and 1 overlapping item skipped. The passes include configuration and repository-structure reviews.” | v2 可保留 8/13 與分類。面試追問為「八個 PASS 中有哪些是文件或配置檢查？」 |
| 12-07 · **MINOR** · Progressive Deployment L605–616、1542 · 已確認 | `✘ Progressive Deployment ....... ( Metric-Driven Canary/Rollouts ) .... [ PLANNED ]` | 內文明確規劃 Kubernetes RollingUpdate，排除 Canary、Blue-Green、Argo Rollouts。總表括號標錯了規劃對象。 | “Progressive Deployment — Kubernetes RollingUpdate validation [PLANNED]. Metric-driven canary rollout and Argo Rollouts are outside the planned scenario.” | v2 的 planned 計數正確。面試追問為「計畫測 readiness 替換，還是有指標門檻的 canary？」 |

### 周邊工程文件 · `docs/DB-Generic-Result-2.md`

| ID／分級／位置／證據狀態 | Original Statement | Technical Analysis、Supporting Evidence 與 Revision Rationale | Proposed Revision | Showcase／面試 |
|---|---|---|---|---|
| DB-01 · **MAJOR** · Evidence `DB-Generic-Result-2`，Settings L34 · 已確認機制，增益待證 | `-c synchronous_commit=off -- 暴力提升寫入吞吐量 (實驗專用) / 消除 WAL 寫入延遲 / TPS: +100% ~ 300%` | 此設定讓交易可在 WAL 持久化之前回覆成功，背景仍須寫 WAL。當機可能使最近已回覆的交易遺失。所引百分比不能直接推廣；也無證據顯示 PED-08 或 PED-12 用了此設定。[原始文件](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986/docs/DB-Generic-Result-2.md?plain=1#L34) · [PostgreSQL asynchronous commit](https://www.postgresql.org/docs/current/wal-async-commit.html) | `-c synchronous_commit=off  # 實驗設定。交易可在 WAL 刷入持久儲存前回覆成功，縮短提交等待；當機時最近已回覆的交易可能遺失。TPS 增益須引用相同工作負載與耐久性設定的成對結果。` | v2 無直接影響。面試談資料無損前要能說明當次 durability 設定。 |

## C. Quantitative Evidence Matrix

「原報告實測」表示有歷史結果記載；「附件」表示本次在所指附件看見對應值或狀態。以下表述可直接作為公開展示口徑。

| Evidence／條件 | 原始數值與量測起訖 | 類型與支持程度 | 適當表述與已知限制 |
|---|---|---|---|
| 07 人工／GitOps；六節點、單副本、296 MB、各 10 次 | Change ready → Application ready；225 → 105 s，−120 s、−53.3% | 原報告平均；分項及算術可重算 | 「此 homelab 的平均交付階段縮短 53.3%。」不含編譯、build、push、CI queue；缺逐次樣本。另列人工 build 85 s、CI pipeline 105 s，均排除。 |
| 07 操作清單 | 10 → 3 個標記 Y 的任務，−70% | 流程盤點；可重算 | 「該流程清單減少七項操作者任務。」不是工時下降 70%，部分任務在前述計時窗之外。 |
| 07 節點擴展 | 1/3/6/12/72 節點；人工 3.75/11.25/22.5/45/270 min，GitOps 均 1.75 min | 模型推估 | 「在人工逐台操作、GitOps 每次提交一次的假設下推估。」未量各節點 rollout 完成時間。 |
| 08 Tier 1，singleton | Pod delete → Ready 5 s；OOM 訊息 → Ready 15 s；liveness 故障 → 恢復 12 s；Recreate 停機 5 s；rollback 總計 8 s | 原報告實測；OOM 有門檻衝突 | 分案報時。Pod deletion 與 process crash 是不同刺激；單副本有停機。原訂 OOM `<15 s` 待裁決。 |
| 08 Tier 2，singleton | drain → service available 7 s，container ready 為 T+6；shutdown → app ready 73 s，NotReady T+52、eviction T+62 | 原報告時間線 | 「計畫性 drain 約 7 秒，節點失效約 73 秒。」後者使用調整過的 10 秒 eviction 設定。drain 的分項含重疊／事件時點，不應相加。 |
| 08 Tier 3，雙副本 registry | Endpoint 移除約 4 s；經入口探測 103/103；另一次 rollout 151/151；報告稱 Ingress sync <1 s | 首案有附件計數；第二案有原文輸出；次秒內部計時證據較弱 | 「兩個不同測試窗內，HTTP 200/302 分別為 103/103、151/151。」沒有連續全流量監測，也沒有從成功計數推算內部同步延遲。 |
| 08 Tier 4，PVC／local-path | Pod 重建後比對消費位置約 15 s；StatefulSet 消失 → Ready 約 20 s；原地卷重用報 0 s | 原報告觀察，marker 與身分檢查 | 「指定資料／marker 可再讀取。」0 s 不代表跨節點 detach/attach 免費，亦無資料庫恢復點。 |
| 08 Tier 5 | CPU 目標 1%、min/max 1/2；GitOps 同步 15 s，報告列 HPA 反應 100 s、1→2；門檻改回 50% 後 2→1 | 原報告實測；縮容原因無法歸因 | 「降低 CPU 目標後觀察到 scale-out。」這是改門檻實驗；scale-in 保留 N/A。 |
| 08 Tier 6 | 三 control-plane、四 worker；非入口節點失效時計數 0 個受影響 Pod；VIP 報 <1 s；scheduler holder 報 5 s | 版本、角色、holder 變動有影像；時間僅原報告 | 「當次觀察到 scheduler Lease 接管，報告記錄約 5 秒。」`kubectl` 串行輪詢間隔含執行時間，不能量毫秒級連續可用性。 |
| 08 全矩陣 | 14 PASS + 1 N/A = 15 | 原始標記可重算；兩個 PASS 的嚴格門檻待裁決 | 「原報告將 14/15 項標為通過。」另外揭露 OOM、HTTP 200-only 兩項。 |
| 09 延遲與 trace | 報告 P95/P99 5–20 → ≥2,000 ms；個別 HTTP 200 紀錄約 2,006–2,010 ms；Tempo 對照 24.85 ms／2.08 s，後者 delay span 2 s | 個別請求及 span 有附件；百分位缺查詢；原列 2.01 s／99.8% 配對待證 | 「成功回應亦可延遲約兩秒；所附 trace 將主要等待定位到注入 span。」不要跨 Trace ID 算比例。 |
| 09 事件處理 | 注入→通知 40 s；收訊→定位 5 s；人工解除→指標恢復 40 s；加總 85 s | 原報告三段；非多事件平均 | 保留分段起訖。30 s LogQL 視窗、10 s 規則評估為畫面配置，不能把 40 s 全部歸因於單一元件。 |
| 10 Vault／PostgreSQL | 預設 2 min、最大 5 min；歷史四項 PASS；GIF 第三輪約 `00:05:09` 查詢成功，`00:05:10` 釋放，`00:07:08` 仍見角色、`00:07:09` 無符合角色 | 配置及輪詢畫面直接支持 | 「斷線後角色持續存在，約在預設租約期限附近消失。」不是 5 分鐘回收實測，也不是毫秒級撤銷延遲。 |
| 11 Operating Model | 無獨立樣本、計時或成功率 | 參考架構 | 引用對應 PED 的個別驗證；不產生平台端到端通過率。 |
| 12 Tier 1，手動改 replicas 1→5 | live change → detection 2 s；之後調和 42 s，總計 44 s | 原報告實測，同一故障鏈 | 「單次 replica drift 約 44 秒收斂。」不延伸至所有資源或所有 Git revision。 |
| 12 Tier 2，invalid image | T+0 壞版、T+2 發現、T+3 觸發回退、T+8 恢復 | 原報告時間線；UI 回歷史版有附件 | 「從壞版起約 8 秒恢復。」不稱自動 Git revert，亦不證明交易 rollback。 |
| 12 Tier 2，Ingress host | 偵測 2 s、報告所列調和 2 s、總恢復 20 s；373/659 成功、286/659 失敗 = 43.40% | 原報告計數及算術支持 | 「人工提交修正後收斂；同次完整探測窗失敗 43.40%。」恢復後成功率若單列，需另有子視窗分母。 |
| 12 Tier 3，clean bootstrap | 資源預備 2 min、cluster bootstrap 7 min、整體 platform ready 約 23 min；影片列 23:02；11 預定操作、0 非預期介入、報告同步 100% | 原報告示範，缺逐 App 分母與重跑分布 | 「從乾淨 homelab 建置到平台就緒約 23 分鐘。」三個時間不可再相加；0 非預期介入也不等於零人工操作。 |
| 12 Tier 3，既有叢集 | namespace 刪除 → T+2 偵測、T+8 資源重建、T+14 Healthy、T+15 完成，0 非預期介入 | 原報告時間線及調和畫面 | 「應用配置約在 T+14 秒回到 Healthy。」無 DB/PVC 還原、RPO 或交易核對。 |
| 12 Tier 4–5 | 改 TEST values，1 個環境檔範圍受影響；報告 0% 意外漂移、100% 配置隔離、90 s；全報告 8/13 PASS | 單次配置比對與架構檢視，狀態總數可重算 | 「受查變更侷限在目標環境的配置。」不稱租戶隔離率、promotion 成功率或稽核覆蓋率。 |

## D. Cross-document & Showcase Consistency

| 內容 | 已核對的落差 | 後續同步文案或處置 |
|---|---|---|
| **PED-09 首頁、T0、案例、Reader、Audit、Handover** | 英繁兩頁 L90、223、227、236 均傳承 2.01 s，案例亦列 99.8%。多份文字一致，但指回同一份有落差的來源。 | 中文可用「**2 秒｜所附 Tempo trace 中的注入延遲 span**」。英文可用 “**2 s · injected-delay span in the captured Tempo trace**.” 案例內加 root span 2.08 s，保留原報告數字待補證的紀錄。[英文頁](https://github.com/Junwu0615/Platform-Genesis/blob/a58b0c3/site/v2/index.html#L83-L94) · [繁中頁](https://github.com/Junwu0615/Platform-Genesis/blob/a58b0c3/site/v2/zh-TW/index.html#L216-L238) |
| **PED-09 偵測鏈** | Audit 將本次偵測歸於 Prometheus／Alertmanager。規則畫面可辨識 Grafana＋Loki；Telegram Firing／Resolved 有畫面。 | 公開表述用「Grafana 評估 Loki 日誌告警並通知 Telegram，工程師用日誌中的 Trace ID 到 Tempo 定位」。保留 Prometheus 作為平台 metrics 元件。 |
| **PED-08 datastore、HA、總數** | Handover 把版本與角色列待查；本次 GIF 已補到這兩項。兩個語言的 `≤5` 比可複核精度更強。原始 PASS 數相符，兩個驗收門檻仍有例外。 | Audit 補 `v1.35.5+k3s1`、三個 etcd roles 及附件，保留 Raft leader 未計時。摘要採「約 5 秒，原報告記錄」。案例的 14/15 增加原始標記及門檻註記。[繁中摘要](https://github.com/Junwu0615/Platform-Genesis/blob/a58b0c3/site/v2/zh-TW/index.html#L77-L94) |
| **PED-07 與 PED-11 的治理描述** | 「完整 audit trail」「Git 是 approval boundary」「implemented promotion」與 PED-12 未評估結果衝突；PED-11 對 PED-12 的引用也擴大了實驗範圍。 | 保留 PED-07 的量測、PED-11 的架構圖。在圖例註明「已示範／參考流程／未評估」，將跨環境核准列為參考流程。 |
| **PED-10 原文與展示** | 原文有斷線觸發、零孤兒與合規性語句；Audit 的 lease 解讀較準確，這次另有 GIF 時間序列支持。 | 保留四項 MVP 原始狀態。案例用「斷線後仍可觀察到角色，約於租約期限後的輪詢消失」。 |
| **PED-12 首頁與恢復案例** | Showcase 將 23 分鐘 bootstrap 與 namespace recovery 分開，比原始總表的 Disaster Recovery 標籤精確。rollback 案例則須補當次 auto-sync 狀態。 | 首頁可繼續主打 bootstrap。保留「0 項非預期介入」。不要將 clean bootstrap、既有 cluster 配置恢復及 stateful restore 合為一個 DR 指標。 |
| **周邊 Markdown** | `README.md` 的 Security & Zero-Trust Architecture 是分類標題；單憑標題不足以判定有合規宣稱。DB 文件的一項 WAL 說明確有機制錯誤。 | 修正範圍限 DB-01。資料庫效能實驗與 PED 儲存情境在配置、版本未對齊前，分別引用。 |

## E. Technical Interview Risk Register

| 面試官可能追問 | 可出示的原始證據 | 必須掌握的原理 | 尚無法證明／應複習的配置或程式 |
|---|---|---|---|
| 「53.3% 的基準是什麼？拿掉的是部署時間還是人的工作？」 | PED-07 L227–266、289–312、371–384 | elapsed time、operator task count、端到端 lead time 分母不同 | 逐次 timestamp、cache 狀態、Ready probe 與功能驗證終點。 |
| 「三台 K3s 用哪個 datastore？你實際看的是哪一場選舉？」 | Tier 6 GIF 的 K3s 版本、角色與 scheduler holder；同期 bootstrap | etcd voter quorum、VRRP 與 VIP、元件各自持有 Lease | `k3s-primary` 設定、Keepalived `advert_int`、scheduler Lease 設定；沒有 etcd leader 變更時間。 |
| 「103/103 為何不等於零停機？14 個 PASS 是否都達門檻？」 | Endpoint GIF、L638 與 L649–668；OOM L225–235 | 串行採樣、HTTP 302、應用成功判據、嚴格不等式 | 200/302 分列、request timestamps、原始 OOM 精度。 |
| 「如何證明 HPA 導致 2→1？換掉 local-path 節點會如何？」 | HPA L938–964、StatefulSet L809–845 | HPA scale 寫入、Deployment template rollout、RWO、PV node affinity | HPA events、Deployment generation、Helm render diff、PV topology。 |
| 「你怎麼知道慢在 SQLite？」 | 同筆 Tempo 圖的 delay、INSERT、SELECT；早期與同期候選 `api.py` | span wall time、async sleep、SQL instrumentation、Trace ID 關聯 | 當次版本、原始 trace JSON、P95/P99 查詢與 histogram buckets。可可靠回答的是「定位到注入 span」。 |
| 「告警在哪裡算？85 秒是否是 MTTR？」 | Grafana 規則圖、L263–266 | LogQL 視窗、rule evaluation、通知傳遞、人工修復與自動解除通知 | alert rule export、群組等待設定、同一 incident 的四個事件 timestamp。 |
| 「應用一斷線，資料庫憑證就失效嗎？」 | Vault role SQL、Script A/B GIF、`SELECT current_user` | DB session、DB 密碼期限、Vault lease、renew、revoke 各自獨立 | 當次 Vault audit event、撤銷失敗重試、既有 session、續租與拒絕測試。 |
| 「從 PR 到 PROD 的同一個版本，能否完整追溯？」 | PED-11 架構及 PED-12 Tier 2/5 狀態 | branch protection、artifact digest、GitOps revision、approval identity、audit retention | 同一次 MR、pipeline、registry digest、Argo operation 的關聯紀錄。 |
| 「為什麼 Git 是壞的還可以自癒？rollback 會改 Git 嗎？」 | `Rollback.gif`、Ingress 修正 commit 的原文、replica drift 案例 | revision rollback、Git revert、auto-sync、self-heal、prune | GIF 的私有來源 repo revision、當時 Application sync policy；本機鏡像未解析畫面中的短 SHA。 |
| 「23 分鐘恢復了哪些資料？14 秒是否達到業務 RTO？」 | PED-12 L742–792、890–921 | bootstrap、配置收斂、健康檢查、備份還原、RTO/RPO | App 清單、readiness 判據、資料備份、還原後交易核對；後兩者未在該案驗證。 |
| 「什麼阻止 TEST 的身分部署到 PROD？」 | Tier 4 values diff、歷史 `pg-apps` AppProject | values 分層、AppSet 生成、AppProject destinations、Argo 與 Kubernetes RBAC | 當次 project policy、service account 權限、跨 namespace／租戶拒絕證據。 |

## F. Controlled Revision Plan

以下是供逐項核准的異動順序。**原始測量數據、歷史 PASS 與附件均保留。**

| 優先 | 文件與章節 | Finding ID | 人工決策及影響 |
|---|---|---|---|
| P0 | PED-08 Tier 6／Final Statistics；Audit、Handover | 08-01、08-02 | 核准更正 dqlite 與版本；另裁決首頁 `≤5` 的精度。將單節點失效與後續雙節點關閉分段引證。 |
| P0 | PED-09 Objective、Phase 2/3、時序圖；雙語摘要及案例 | 09-01、09-02、09-03 | 核准告警鏈及圖上可見 trace 的文案。**獨立數據裁決**為 2.01 s／99.8% 應保留作待證歷史主張，或由另一筆同 ID trace 補足。 |
| P0 | PED-10 Mechanism、Sequence、MVP 第四列 | 10-01、10-02 | 核准拆開 disconnect、expiry 與角色消失；沿用四個原始 PASS，縮小安全結論。 |
| P1 | PED-08 Tier 1、3、4、5／總表 | 08-03 至 08-07 | **兩項獨立驗收裁決**為 `<15` 對 `15`、HTTP 200-only 對 200/302。先附例外說明；只有原始高精度時間、狀態碼分列或人工裁決足以變更審查判定。 |
| P1 | PED-12 Tier 2、3、4、5／總表 | 12-01 至 12-07 | 區分 UI rollback 與 Git revert、人工修正與 self-heal、配置恢復與資料恢復；保留所有原始時點及 8/13 狀態。 |
| P1 | PED-11 Implemented Capabilities、Supporting Reports | 11-01、11-02 | 標出設計與已驗證能力，收窄 promotion／Vault 引用，固定引用版本。 |
| P2 | PED-07 Quantitative、Scaling、Industry Comparison；PED-09 Phase 4／Statistics | 07-01 至 07-04、09-04、09-05 | 保留 53.3% 與三段時間，補測量母體、採樣及終點；縮小複雜度、稽核與吞吐量敘述。 |
| P2 | `DB-Generic-Result-2.md` Settings | DB-01 | 僅校正 asynchronous commit 語意。TPS 數字若要保留作成果，另附成對測試條件。 |

## G. Session Persistence Plan 與人工核准關卡

核准後，建議將本次 A–G 以獨立新增文件保存至 `docs/showcase/engineering-documentation-review.md`。每個 Finding 保留 **本次基線、原始引用版本、附件、分析、替換文案、人工決定**，並用 `待裁決／核准／退回／已補證` 記錄生命週期。對原始數據有爭議者，同時保存「原報告所載」與「本次復核可支持」兩欄，避免後續讀者誤以為原實驗曾重新執行。

後續 Handover 適合追加三項內容：已核准的 Finding ID、仍待提供的歷史證據、下一次允許修改的檔案及章節。最值得保存的補證材料依序為 **PED-09 同一 Trace ID 的原始 spans、PED-08 故障與 Lease 的共同時間線、HTTP 狀態碼分列與 OOM 原始計時、PED-12 的 App 清單與歷史 GitOps revisions**。

**結束時 Git 複核**：Repository 為 `/home/pc/git_project/Platform-Genesis`，branch 為 `feat/engineering-evidence-showcase`，HEAD 仍為 `a58b0c32219a048a546e262d5c1d2d9a5e5c8dff`。`git status --porcelain=v2 --branch --untracked-files=all` 僅回傳 branch 與 OID，工作樹、index 均乾淨。本報告僅交付於對話，未新增或修改文件、網站、平台實作或歷史證據。**目前停於人工核准關卡。**

## Human Decision · 受控修訂與簡報交接

上述 A–G 為原始審查時點的完整紀錄。下表記錄後續人工裁決，適用於本基線上的未提交修訂。

| Finding ID | 人工決定與處理結果 |
|---|---|
| 07-01、07-02 | 保留兩組平均及步驟盤點；逐次樣本與散布待補。 |
| 07-03、07-04 | 多節點限於推估，稽核限於 Git 與同步紀錄。 |
| 08-01、08-02 | 採 embedded etcd；scheduler 接管約 5 秒，其他選舉未計時。 |
| 08-03、08-04 | 原門檻與歷史 PASS 保留，兩案各附 Technical Review Note。 |
| 08-05、08-06、08-07 | 採 Recreate，scale-in 原因未辨識，資料檢查限原節點指定 marker。 |
| 09-01、09-02 | 採 Grafana Alerting／Loki。雙語代表數字採同筆 root span 2.08 秒及約 2 秒 delay span；2.01 秒與 99.8% 的配對待證。 |
| 09-03、09-04、09-05 | 注入限應用層，歷史 SHA、百分位與吞吐量待證；85 秒僅為分段和。 |
| 10-01、10-02 | 區分斷線、租約與回收，保留四項原始 PASS；最小權限與組織合規未驗證。 |
| 11-01、11-02 | Promotion／Approval 屬參考設計，引用僅涵蓋實際受測能力。 |
| 12-01、12-02、12-03 | 分列歷史 revision 回退、人工改正 desired state、既有叢集配置恢復。 |
| 12-04、12-05 | 保留約 23 分鐘、11 預定操作、0 非預期介入；App 分母待證。環境分層限配置層。 |
| 12-06、12-07 | 保留全部歷史狀態；planned 情境為 Kubernetes RollingUpdate。 |
| DB-01 | 校正非同步提交的持久性代價；TPS 增益須有成對測量。 |

下一階段簡報以 C 節量化矩陣與 E 節風險登錄為基礎。主案例採 23 分鐘 bootstrap，輔以 scheduler Lease 或同筆 Tempo trace；各自交代測量起訖、人工操作、可辨識的歷史證據及限制。原始 SHA 連結繼續作為歷史定位。人工提交後方可新增指向修訂版的永久連結。

## 最終人工驗收 · Controlled Revision & Narrative Refinement

使用者已驗收受控修訂與敘事精修，並分別手動提交至 `6bda6f6b9d19bbb80b08439b2efc88c1bf9aec06` 與 `dfc1f664a42c78c54bcebe3de6ab5bf0d549903b`。上方 A–G 與 Human Decision 表保留 28 項 Finding 的原始分析及裁決。最終修正文案以後一提交的六份 PED、DB-01 與 Showcase v2 英繁頁面為準。原始證據仍固定於 `f8c07986c4f0f68aa5258c767cac4cb8f3647e8c`。

| Finding | 最終核准表述 |
|---|---|
| 08-03 · OOM Recovery | 公布結果 15 秒。原門檻嚴格小於 15 秒。依公布精度未達門檻，保留歷史 PASS。 |
| 08-04 · Endpoint Failover | 103/103 是 HTTP 200 與 302 的合計。腳本未分列狀態碼，無法核對原訂全數 HTTP 200。保留歷史 PASS。 |

兩案的最終判定已納入 PED-08 Technical Review Notes 與 v2 英繁 Evidence Reader。最終量化口徑、證據位置及 Localization 路線以 [Session Handover 的最終交接](./session-handover.md) 為準。Technical Interview Presentation 排在 Localization 與雙語一致性驗收之後。
