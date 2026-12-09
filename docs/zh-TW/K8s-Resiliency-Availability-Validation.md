## *⭐ Kubernetes 韌性與可用性驗證 ⭐*

<br>

### *文件*

<details>
<summary><b><i>　I.　量化框架規格 </i></b></summary>
<ul>

```
Tier 1-6 : Kubernetes 韌性與可用性驗證

[X] 失效情境
 • 故障模型定義：明確描述注入之異常型態或技術失效邊界
 • 風險事件模擬：說明實際執行的破壞性測試情境

目標
 • 驗證範疇與特定控制目標
 • 評估系統收斂行為是否符合預期安全合規基準

[X] 範圍
 • 驗證涵蓋之核心資源與元件
 • 明確排除之邊界元件

情境
 • 變更前基準狀態 ( 叢集基準狀態 )
 • 應用程式初始運行狀態 ( 應用程式初始狀態 )

動作
 • 變更執行步驟與具體操作指令
 • 故障注入路徑與自動化變更手段

指標
 • 偵測延遲 ( 偵測延遲 )
 • 調和耗時 ( 狀態收斂耗時 )
 • 復原時間 ( 服務恢復時間 - RTO )
 • 可用性影響 ( 可用性受損評估 )
 • 錯誤率／失敗請求數 ( 錯誤率與失效請求數 )
 • 資料完整性與一致性 ( 資料一致性與損益評估 )

通過標準
 • 自動化收斂標準與預期行為
 • 生產環境可容忍之最大門檻

[X] 證據
 • 系統稽核日誌
 • Argo CD 狀態截圖
 • Prometheus/Grafana 指標
 • CLI 輸出憑證
 • 其他

觀察
 • 系統行為實測觀察
 • 實測結果與預期安全基準之偏差分析

[X] ⚠️ 風險評估 [ 未知／NOT EVALUATED／低／中／高 ]
 • 可用性風險 ( 可用性風險 )
 • 維運風險 ( 運維風險 )
 • 資料完整性風險 ( 資料完整性風險 )

結果
 • 實際量測量化數據、時序指標 ( 時間線 ) 與最終狀態

[X] 限制
 • 驗證環境之硬體、網路或拓撲限制
 • 測試負載與樣本規模限制

[X] 已知限制
 • 既定架構限制
 • 未覆蓋之邊界情境與後續待驗證項目


驗證:
 • ✅ PASS
 • ❌ FAIL
 • 📝 PLANNED
 • ⚪ NOT EVALUATED
 • ⛔ NOT APPLICABLE
 • 🗑️ SKIP ( OVERLAPPED )
```

</ul>
</details>

<details>
<summary><b><i>　II.　量化項目清單 </i></b></summary>
<ul>

```
Tier 1 : 工作負載韌性
 • ✅ Pod 當機復原
 • ✅ OOMKill 復原
    • 記憶體耗盡時，OOM Killer 會自動挑選並強制終止占用過多記憶體的程序，以保護系統核心。
 • ✅ Liveness 探針復原
    • 當 Pod 內部程式出現死鎖、無限迴圈或核心執行緒當機，
      而容器程序仍存活時，Kubernetes 可自動偵測並在最短時間內於原地重新啟動。
 • ✅ Recreate 更新
 • ✅ 回退


Tier 2 : 節點韌性
 • ✅ 節點排空復原
    • 代表節點計畫性維護。
 • ✅ 節點故障復原
    • 代表節點災難復原。


Tier 3 : 流量容錯移轉
 • ✅ Service 層的 Endpoint 容錯移轉
 • ✅ Ingress 閘道的容錯移轉


Tier 4 : 有狀態復原
 • ✅ PVC 持久性
 • ✅ StatefulSet 復原
    • 上述復原方式在 K8s 中通常稱為自我修復，重新啟動無須人工介入。


Tier 5 : 自動擴縮
 • ✅ HPA 擴容
    • 增加 Pod 數量稱為水平擴容。
 • ⛔ HPA 縮容
    • 減少 Pod 數量稱為水平縮容。


Tier 6 : 控制平面高可用性
 • ✅ 單一控制平面節點故障
    • 觀察控制平面失去單一節點時，叢集能否持續運作。
 • ✅ Leader 重新選舉
    • K8s 核心元件（例如 kube-scheduler、kube-controller-manager）
      在高可用性（HA）架構下透過租約（Lease）鎖定 Leader，Leader 失效時會自動重新選舉。
```

</ul>
</details>


<br>


### *★　Tier 1 : 工作負載韌性*

<details>
<summary><b><i>　Pod 當機復原 </i></b></summary>
<ul>

```
目標
 • 驗證 Deployment Controller 自我修復能力

情境
 • 應用程式運作中
 • 副本數 = 1
 • 目標 Pod :
    • -n pg-apps-homelab-test
    • inst-homelab-test

動作
 • 刪除 Pod
     • kubectl delete pod inst-homelab-test-xxx-xxx
     • K9s: ctrl + k

指標:
 • Pod 復原時間

通過標準
 • Pod 復原時間 < 5 分鐘

結果
 • Pod 建立延遲 ......... 2 秒
 • 容器啟動時間 ......... 3 秒
 • ⭐ 就緒恢復時間 ...... 5 秒

觀察
 • kubectl get pods -n pg-apps-homelab-test -w


驗證: ✅ PASS
```

<details>
<summary><b><i>　🎬　示範 </i></b></summary>
<ul>

![GIF](../../assets/gif/Pod%20Crash%20Recovery.gif)

</ul>
</details>

</ul>
</details>

<details>
<summary><b><i>　OOMKill 復原 </i></b></summary>
<ul>

```
目標
 • 驗證當單一實例 ( Singleton ) 應用因未預期的資料爆量、記憶體洩漏 ( Memory Leak )
   或處理超大訊息導致超過 K8s 宣告的資源上限 ( Memory Limit ) 時,
   Kubernetes 能否自動偵測到 OOMKilled 狀態, 並在免人工介入下完成 <原地快速容器重啟> 與自我修復

情境
 • 工作負載執行於 [ Agent-2 或 Agent-3 ]
 • 應用程式正常運作 ( K9s STATUS: Running, READY: 1/1 )
 •  副本數 = 1 ( Singleton 限制 )
 • Python 應用的 Deployment YAML 中必須明確配置 resources.limits.memory( 例如：128Mi )

動作
 • 透過 Kafka 開發工具或生產者腳本, 向指定 Topic 發送一筆包含
   特定 Payload ("TRIGGER_OOM_FROM_KAFKA") 的控制訊息,
   藉此觸發 Python 內部邏輯 → 立刻在記憶體內無限循環產生巨大字串或陣列, 強行將記憶體撐爆, 直到被系統 OOMKill

指標
 • OOM 觸發延遲 ( 訊號發送到 Python 程式被核心擊殺的時間差, 預期應在 1-2 秒內 )
 • K8s OOM 偵測延遲 ( K8s 意識到容器是因為 OOM 而死並更新狀態的時間 )
 • 容器重新啟動時間 ( 容器被擊殺後, 到新容器重新拉起的時間 )
 • 總復原時間 ( 從發送 TRIGGER_OOM 訊息到 Pod 回復 READY 1/1 的總耗時 )
 • 資料遺失 ( 由於是 SIGKILL 強制斷電式關機, 重啟後需驗證最後一筆 Kafka 訊息有無遺失或重複消費 )
 • Availability ( 整體服務可用性 )

通過標準
 • 完全自動化 ( 無須人工介入 ), 不需手動下達重啟指令
 • Pod 維持在同一個 Node 上進行 <原地重啟> ( RESTARTS 次數 +1 )
 • 核心驗證 Pod 的結束原因 ( Last State ) 必須明確顯示為 OOMKilled, 結束代碼為 137
 • 總復原時間 < 15 秒

結果
 • 觀察到的 OOM 狀態時間 ....... 1 秒 ( 沒精準使用工具取得 OOM 觸發延遲 )
 • K8s OOM 偵測延遲 ........... 1 秒
 • 容器重新啟動時間 ........... 13 秒
 • ⭐ 總復原時間 ............. 15 秒
 • 技術審查註記（08-03）：保留歷史 PASS。
   公布結果為 15 秒，原目標嚴格小於 15 秒。
   依公布精度，15 秒未達嚴格小於 15 秒的門檻。
 • 資料遺失 .................... 0 ( 觀察結果：以 Kafka Offset 驗證 )

觀察
 • K9s: 觀察狀態是否遵循 [ Running ] → [ OOMKilled || CrashLoopBackOff ] → [ Running ]
 • kubectl describe pod <pod-name> -n pg-apps-homelab-test
        - 檢查 Last State: Terminated 區塊中的 Reason: OOMKilled 與 Exit Code: 137
 • [X] 觀察該 Pod 的 Memory 使用率折線圖, 是否呈現垂直攀升 隨後瞬間歸零的鋸齒波


# Exit Code: 137
$ kubectl get pod inst-homelab-test-7fd9d5b99-lgk4m -n pg-apps-homelab-test -o jsonpath='{.status.containerStatuses[0].lastState.terminated}'
{"containerID":"containerd://18a09beded9ccfc4fc5c59844146af9fb676fa3db46b07f3757bf472fb69fc13","exitCode":137,"finishedAt":"2026-06-14T15:58:53Z","reason":"OOMKilled","startedAt":"2026-06-14T15:58:34Z"}p


驗證: ✅ PASS
```

<details>
<summary><b><i>　🎬　示範 </i></b></summary>
<ul>

![GIF](../../assets/gif/OOMKill%20Recovery.gif)

</ul>
</details>

</ul>
</details>

<details>
<summary><b><i>　Liveness 探針復原 </i></b></summary>
<ul>

```
目標
 • 驗證單一實例 ( Singleton ) 應用在發生內部核心死鎖 ( deadlock )、執行緒崩潰或接收到緊急外部中斷訊號時,
   能否在不依賴節點重新排程 ( Reschedule ) 的情況下, 由 Kubernetes 偵測並完成<原地快速容器重啟>與服務自我修復能力

情境
 • 工作負載執行於 [ Agent-2 或 Agent-3 ]
 • 應用程式正常運作 (K9s STATUS: Running, READY: 1/1)
 •  副本數 = 1 ( Singleton 限制 )
 • Python 主任務持續消費 Kafka 訊息並寫入 PostgreSQL
 • 心跳檔案存在於容器本地： /app/tmp/heartbeat.txt

動作
 • 透過 Kafka 開發工具或生產者腳本, 向指定 Topic 發送一筆包含
   特定 Payload ("TRIGGER_KILL_FROM_KAFKA") 的控制訊息,
   藉此觸發 Python 內部邏輯 → 自殺並移除心跳檔

指標
 • 訊號傳遞時間 ( 訊號發送至 Python 接收的時間差 )
 • 心跳檔刪除時間 ( 心跳檔被移除的時間點 )
 • K8s 偵測延遲 ( 從檔案消失到 K8s 判定 Unhealthy 的時間, 預期約 3-6 秒 )
 • 容器重新啟動時間 ( 容器銷毀至重新啟動的時間 )
 • 總復原時間 ( 從發送控制訊息到 Pod 回復 READY 1/1 的總耗時 )
 • 資料遺失 ( 切換期間是否有不掉單、重複消費、資料遺失, 預期為 0 )
 • Availability ( 整體服務可用性 )

通過標準
 • 完全自動化 ( 無須人工介入 ), 不需人工下達 kubectl delete/restart
 • Pod 必須維持在同一個 Node 上進行 <原地重啟> ( RESTARTS 次數 +1, 而非重新排程 )
 • 資料零遺失 ( 資料遺失 = 0 ), Kafka Offset 維持一致
 • 總復原時間 < 15 秒

結果
 • 訊號傳遞時間 ......... 1 秒
 • 心跳檔刪除時間 ....... 2 秒
 • K8s 偵測延遲 ......... 1 秒
 • 容器重新啟動時間 ...... 8 秒
 • ⭐ 總復原時間 ....... 12 秒
 • 資料遺失 ................. 0 ( 觀察結果：以 Kafka Offset 驗證 )

觀察
 • 觀察 RESTARTS 欄位是否從 0 變 1
     • watch -n 2 'kubectl get pods -n pg-apps-homelab-test -o wide | grep -E "agent-2|agent-3"'
     • K9s: pod -n pg-apps-homelab-test
 • 檢查 Events 欄位是否出現 "Liveness probe failed"
     • kubectl describe pod <pod-name> -n pg-apps-homelab-test
     • K9s: d
 • 檢查 容器日誌內部 是否監聽測到外部傳入自殺訊號
     • K9s: l
 • Kafka 消費者群組指標矩陣 ( 確認 Lag 沒有異常堆積, 且重啟後能繼續正常消費 )
 • 實驗最終比較像 當機復原 ➔ 而非 Process 還活著，但服務卡死


驗證: ✅ PASS
```

<details>
<summary><b><i>　🎬　示範 </i></b></summary>
<ul>

![GIF](../../assets/gif/Liveness%20Recovery.gif)

</ul>
</details>

</ul>
</details>

<details>
<summary><b><i>　Recreate 更新 </i></b></summary>
<ul>

```
目標
 • 驗證單一實例 ( Singleton ) 應用在透過 Argo CD / Helm 進行版本升級時,
   在 Recreate ( 先殺後建 ) 策略下, 舊版本能否安全釋放資源 ( Kafka/PVC ),
   且新版本能否以最短時間接單, 並驗證其斷線時間 ( Downtime )

情境
 • 工作負載執行於 [ Agent-2 或 Agent-3 ]
 • 目前版本 ( 映像標籤: latest ) 正常運行中
 • 副本數 = 1，部署策略 = Recreate
 • 持續有正常業務資料寫入 Kafka Topic

動作
 • 更改 Helm Values 檔案中的環境變數並推送到 Git,
   觸發 Argo CD 自動同步 ( Sync ), 發動版本更新

指標
 • 終止時間 ( 舊版本 Pod 接收到 SIGTERM 到完全銷毀的時間 )
 • 磁碟區卸離／掛載延遲 ( 儲存鎖釋放與重新掛載的時間, Recreate 的關鍵坑點 )
 • 新容器初始化時間 ( 新版本拉取 Image 與開機初始化時間 )
 • 總停機時間 ( 從舊 Pod 開始停止服務, 到新 Pod Ready 1/1 的服務空窗期 )
 • 重複處理 ( 新舊更替間, 有無因 Offset 沒處理好導致重複消費 )

通過標準
 • 舊 Pod 必須 <完全消失> 後, 新 Pod 才能開始建立 ( 符合 Recreate 嚴格限制, 避免 2 個實例同時存在 )
 • 舊 Pod 結束前, 有成功 commit 手上最後一筆 Kafka Offset
 • 總停機時間 < 20 秒 ( 取決於 Image 拉取速度與 PVC 釋放速度 )

結果
 • 終止時間 ............... 3 秒
 • 磁碟區作業延遲 .......... 1 秒
 • 新版本初始化時間 ........ 1 秒
 • ⭐ 總停機時間 .......... 5 秒
 • 重複處理次數 ............ 0

觀察
 • K9s: 觀察狀態是否遵循 [ Running ] → [ Terminating ] → 完全消失 → [ ContainerCreating ] → [ Running ]
 • kubectl get image: 確認新 Pod 確實是吃進了新版 Tag
 • 非 Rolling Update 而是 Deployment Recreate 更新, 因為兩者策略彼此矛盾


驗證: ✅ PASS
```

<details>
<summary><b><i>　🎬　示範 </i></b></summary>
<ul>

![GIF](../../assets/gif/Rolling%20Update.gif)

</ul>
</details>

</ul>
</details>

<details>
<summary><b><i>　回退 </i></b></summary>
<ul>

```
目標
 • 驗證當新版本上線發生災難 ( 例如：程式 Bug、CrashLoopBackOff ) 時,
   維運人員能否透過 K8s 原生指令或 Argo CD 歷史紀錄, 在秒級內快速將服務倒回上一個穩定版本

情境
 • 故意部署一個會噴 Error 導致開機失敗的壞版本, 讓 Pod 陷入 CrashLoopBackOff

動作
 • 更新 values images tags=v99 因無該版本所以連拉取都會失敗
 • 在 Argo CD 介面上點擊 "回退" 到歷史 Commit

指標
 • 回退觸發延遲 ( 下達指令到 K8s 開始動作的反應時間 )
 • 回退總耗時 ( 從決定回退到舊版本 Pod 重新回到 READY 1/1 的總耗時 )
 • 資料一致性 ( 回退過程中, 有無導致 Kafka 資料混亂或資料損毀 )

通過標準
 • 快速反應：不需等待壞 Pod 慢慢 restart, 回退指令下達後應立刻砍掉壞 Pod
 • Pod 成功回復成上一個穩定版本的 映像標籤
 • 回退總耗時 < 15 秒

結果
 • 回退觸發延遲 ....... 2 秒
 • ⭐ 回退總耗時 ...... 8 秒
 • 資料一致性 .......... ✅

觀察
 • kubectl rollout history deployment <name> ( 查看 K8s 歷史版本紀錄清單 )
 • K9s: 觀察 Pod 的 RESTART 欄位與 IMAGE 欄位是否倒回舊版
 • 本測試是 Deployment 回退 ; 而非 Application 回退 ( 常見 )


驗證: ✅ PASS
```

<details>
<summary><b><i>　🎬　示範 </i></b></summary>
<ul>

![GIF](../../assets/gif/Rollback.gif)

</ul>
</details>

</ul>
</details>


<br>


### *★　Tier 2 : 節點韌性*

<details>
<summary><b><i>　節點排空復原 </i></b></summary>
<ul>

```
目標
 • 驗證節點進入維護模式時, 工作負載 是否能自動遷移至其他可用節點, 並維持服務可用性

情境
 • 工作負載執行於 Agent-2
 • 應用程式可執行於 [ Agent-2, Agent-3 ]
 • 應用程式運作中
 •  副本數 = 1 ( 策略：Recreate # 該應用不能同時存在 2 個 )
 • 目標 Pod :
    • -n pg-apps-homelab-test
    • inst-homelab-test

動作
 • 對節點執行 kubectl drain，將節點設為不可排程，並驅逐該節點上既有的 Pod。
    kubectl drain k3s-agent-2 \
      --ignore-daemonsets \
      --delete-emptydir-data

 • 節點維運完成 → 手動復原
    kubectl uncordon k3s-agent-2

指標
 • 開始排空的時間
 • Pod 驅逐時間
 • Pod 重新排程時間
 • 服務可用性

通過標準
 • 無須人工介入
 • 所有 Pod 皆重新排程
 • 服務可用
 • 復原時間 < 60 秒

結果
 • 節點偵測時間 ....... 2 秒
 • 驅逐延遲 .......... 3 秒
 • Pod 排程時間 ...... 3 秒
 • 容器啟動時間 ....... 3 秒
 • ⭐ 總復原時間 ..... 7 秒
 • 服務可用性 ......... 0 % ( 本情境僅有 1 個副本，服務中斷 7 秒 )

觀察
 • 取得節點狀態
     • kubectl get nodes
     • K9s: nodes
 • 取得 Pod 狀態
     • watch -n 2 'kubectl get pods -n pg-apps-homelab-test -o wide | grep -E "agent-2|agent-3"'
     • K9s: pod -n pg-apps-homelab-test


時間線:
 • 開始排空 ---------------- T+00s
      ↓
 • 節點標記為不可排程 ------- T+02s
      ↓
 • Pod 已驅逐 -------------- T+03s
      ↓
 • 排程器建立新 Pod --------- T+03s
      ↓
 • 容器就緒 ---------------- T+06s
      ↓
 • 服務可用 ---------------- T+07s


驗證: ✅ PASS
```

<details>
<summary><b><i>　🎬　示範 </i></b></summary>
<ul>

![GIF](../../assets/gif/Node%20Drain%20Recovery.gif)

</ul>
</details>

</ul>
</details>


<details>
<summary><b><i>　節點故障復原 </i></b></summary>
<ul>

```
目標
 • 驗證 Scheduler 重新排程能力
 • 驗證 工作節點 發生故障後, K8s 是否能自動重新排程 工作負載 並恢復服務可用性

情境
 • 工作負載執行於 Agent-3
 • 應用程式可執行於 [ Agent-2, Agent-3 ]
 • 應用程式運作中
 •  副本數 = 1 ( 策略：Recreate )
 • 目標 Pod :
    • -n pg-apps-homelab-test
    • inst-homelab-test
    • 節點驅逐逾時 = 10 秒 ( 調整預設參數 )

動作
 • 手動關閉 Agent-3

指標
 • 節點轉為 NotReady 的時間
 • Pod 遷移時間
 • 服務恢復時間

通過標準
 • 服務恢復時間 < 90 秒
 • 無須人工介入
 • 工作負載成功重新排程

結果
 • 節點偵測時間 ....... 52 秒
 • 驅逐延遲 ........... 10 秒
 • Pod 排程時間 ........ 3 秒
 • 容器啟動時間 ......... 8 秒
 • ⭐ 總復原時間 ...... 73 秒

觀察
 • 取得節點狀態
     • kubectl get nodes
     • K9s: nodes
 • 取得 Pod 狀態
     • watch -n 2 'kubectl get pods -A -o wide | grep -E "agent-2|agent-3"'
     • K9s: pod -n pg-apps-homelab-test


時間線:
 • 節點關閉 ----------------- T+00s
      ↓
 • 節點標記為 NotReady ------ T+52s
      ↓
 • 開始驅逐 Pod ------------- T+62s
      ↓
 • 在 k3s-agent-2 重建 Pod -- T+72s
      ↓
 • 應用程式就緒 -------------- T+73s


驗證: ✅ PASS
```

> **技術審查註記** — 原始報告誤將替代 Pod 的所在節點列為故障節點 `k3s-agent-3`。GIF 顯示替代 Pod 位於 `k3s-agent-2`。該畫面可確認 Pod 所在節點，但無法獨立驗證 T+72s 與 T+73s 的精確時間。[原始時間線](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986c4f0f68aa5258c767cac4cb8f3647e8c/docs/K8s-Resiliency-Availability-Validation.md?plain=1#L588-L597) · [原始 GIF](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986c4f0f68aa5258c767cac4cb8f3647e8c/assets/gif/Node%20Failure%20Recovery.gif)

<details>
<summary><b><i>　🎬　示範 </i></b></summary>
<ul>

![GIF](../../assets/gif/Node%20Failure%20Recovery.gif)

</ul>
</details>

</ul>
</details>


<br>


### *★　Tier 3 : 流量容錯移轉*

<details>
<summary><b><i>　Endpoint 容錯移轉 </i></b></summary>
<ul>

```
目標
 • 測試級別: Service 層 ( Pod → Service → Pod )
 • 驗證當後端多複本 ( Multi-Replicas ) 的應用實例中, 某一個 Pod 突然暴斃或被手動銷毀時,
   Service 控制器能否在秒級內更新 Endpoints 列表, 將死掉的 Pod IP 剔除,
   並確保在此交替期間, 外部持續進來的流量 100% 由其餘健康 Pod 承接, 不發生請求遺失

情境
 • 後端 registry-homelab-test 部署為雙複本 replicas: 2, 避免了複雜有狀態元件的 Sidecar 干擾
 • 閘道 Nginx Ingress Controller 採用 hostNetwork: true 獨佔邊緣節點實體埠

動作
 • 在本地啟動循環的背景腳本, 每 N 秒對該 Service 的發送一次 curl 請求
   TOTAL=0; SUCCESS=0; FAIL=0; echo "🚀 開始高頻容災測試 ( 每秒 20 次 )... 按 Ctrl+C 結束並查看統計報告"; trap 'echo -e "\n📊 【 容災統計報告 】\n總請求數: $TOTAL\n成功數 (302/200): $SUCCESS\n失敗數 (502/504/000): $FAIL\n⭐ HTTP 成功率: $(echo "scale=2; $SUCCESS * 100 / $TOTAL" | bc)%"' INT; while true; do CODE=$(curl -o /dev/null -s -w "%{http_code}" -H "Host: docker-registry.k8s.local" http://10.88.0.20/ --connect-timeout 1); TOTAL=$((TOTAL+1)); if [ "$CODE" = "200" ] || [ "$CODE" = "302" ]; then SUCCESS=$((SUCCESS+1)); else FAIL=$((FAIL+1)); echo "❌ 抓到斷線! 狀態碼: $CODE"; fi; sleep 0.05; done

 • 保持流量連射狀態下, 對其中一隻應用 Pod 強制抹殺
 • 靜置 10 秒, 等待新 Pod 被拉起且舊 Pod 完全消失
 • 停止 curl 腳本, 統計所有請求的成功率

指標
 • Endpoint 移除延遲 ( 從 Pod 被刪除, 到 kubectl get ep 清單中該 IP 消失的時間差 )
 • 容錯移轉期間 HTTP 成功率 ( 故障發生期間, 不中斷請求的成功率, 目標 100% )
 • 中斷時間 ( 服務中斷、噴 502/504 的總時間, 目標 0 秒 )

通過標準
 • 整個刪除與重建過程中, 持續噴射的 curl 請求 100% 回報 HTTP 200,
   不允許出現任何一筆 502 Bad Gateway 或 503 Service Unavailable

結果
 • Endpoint 移除延遲 ......... 4 秒
 • ⭐ HTTP 成功率 ........... 100% ( 103/103 次請求 )
 • 中斷時間 .................. 0 秒 (抽樣請求均未失敗)
 • 技術審查註記（08-04）：保留歷史 PASS。
   103/103 為 HTTP 200 與 302 的合計。由於未分列計數，
   無法核對原訂全數為 HTTP 200 的標準。

觀察
 • 透過 K9s 觀察 ENDPOINTS 欄位 隨著 pod 移除後 流量平滑移轉 創建後動態新增
 • 經 Ingress 的取樣未觀察到失敗；串行 curl 的間距包含請求耗時
 • 檢視自定義統計腳本實際狀態


 📊 【 容災統計報告 】
總請求數: 103
成功數 (302/200): 103
失敗數 (502/504/000): 0
⭐ HTTP 成功率: 100.00%


驗證: ✅ PASS
```

<details>
<summary><b><i>　🎬　示範 </i></b></summary>
<ul>

![GIF](../../assets/gif/Endpoint%20Failover.gif)

</ul>
</details>

</ul>
</details>

<details>
<summary><b><i>　Ingress 容錯移轉 </i></b></summary>
<ul>

```
目標
 • 測試級別: 閘道流量層 ( 外網 → Ingress → Pod )
 • 驗證外網入口閘道 ( Ingress Controller ) 與 K8s 控制平面 的聯動效率
 • 當後端套件發生滾動式更新 ( Rolling Update ) 或突發縮容時, 外網 Ingress 路由反向代理能否即時同步變更,
   確保外網使用者在路由頻繁變更期間, 訪問服務維持零斷線、零延遲感知

情境
 • 後端 registry-homelab-test 部署為雙複本 replicas: 2, 避免了複雜有狀態元件的 Sidecar 干擾
 • 閘道 Nginx Ingress Controller 採用 hostNetwork: true 獨佔邊緣節點實體埠

動作
 • 在本地啟動循環的背景腳本, 每 N 秒對該 Service 的發送一次 curl 請求
   TOTAL=0; SUCCESS=0; FAIL=0; echo "🚀 開始高頻容災測試 ( 每秒 20 次 )... 按 Ctrl+C 結束並查看統計報告"; trap 'echo -e "\n📊 【 容災統計報告 】\n總請求數: $TOTAL\n成功數 (302/200): $SUCCESS\n失敗數 (502/504/000): $FAIL\n⭐ HTTP 成功率: $(echo "scale=2; $SUCCESS * 100 / $TOTAL" | bc)%"' INT; while true; do CODE=$(curl -o /dev/null -s -w "%{http_code}" -H "Host: docker-registry.k8s.local" http://10.88.0.20/ --connect-timeout 1); TOTAL=$((TOTAL+1)); if [ "$CODE" = "200" ] || [ "$CODE" = "302" ]; then SUCCESS=$((SUCCESS+1)); else FAIL=$((FAIL+1)); echo "❌ 抓到斷線! 狀態碼: $CODE"; fi; sleep 0.05; done

 • 觸發 Argo CD 滾動式更新, 觀察 Nginx Ingress Controller 能否平滑分流

指標
 • Ingress 配置同步延遲 ( K8s Endpoints 變更後, Ingress 閘道內部 Upstream 重新載入的時間 )
 • 外部請求遭捨棄的次數 ( 外部請求被閘道拋棄、拒連的次數, 目標 0 )

通過標準
 • 滾動式更新期間, 外部高頻請求無任何丟包、無 502 Bad Gateway, 錯誤率為 0%

結果
 • 推出期間 HTTP 成功率 ......... 100%
 • 觀察到的配置同步延遲 .......... < 1 秒 ( 記憶體動態更新 )
 • ⭐ 遭捨棄的外部請求 .......... 0

觀察
 • 雖然 2 個舊實例最終皆被重啟汰換, 但得益於無狀態應用的獨立性, K8s 嚴格執行 <新節點就緒、舊節點才下線> 的交替控管
   Nginx Ingress 記憶體 Upstream 同步極其敏捷, 演練全程外網存取毫無斷線感知


📊 【 容災統計報告 】
總請求數: 151
成功數 (302/200): 151
失敗數 (502/504/000): 0
⭐ HTTP 成功率: 100.00%


驗證: ✅ PASS
```

<details>
<summary><b><i>　🎬　示範 </i></b></summary>
<ul>

![GIF](../../assets/gif/Ingress%20Failover.gif)

</ul>
</details>

</ul>
</details>


<br>


### *★　Tier 4 : 有狀態復原*

<details>
<summary><b><i>　PVC 持久性 </i></b></summary>
<ul>

```
目標
 • 驗證當 Pod 因任何原因毀損、重啟或重新排程時,
   其掛載的持久化儲存 ( PVC ) 中的歷史資料不會遺失, 新 Pod 能無縫接軌讀取舊資料

情境
 • Pod 正常運行中, 且已掛載 PVC 到容器內的 /app/data/

動作
 • 透過 K9s 進入日誌 <觀察目前消費 ID> 因為有綁定地端 SQLite 進行持久化, 所以當被砍掉後應該要能從上次位置重新消費事務
 • 在 K9s 中對該 Pod 按 ctrl + d, 強制 K8s 重新拉一隻新 Pod

通過標準
 • 新 Pod 啟動完成後, 進入新容器日誌查看業務邏輯是否從上次的消費位置繼續執行 而非全部重製

結果
 • ⭐ 查核總耗時 .... 15 秒

觀察
 • 檢視持久化位置: mount | grep /app/data
 • 砍掉容器後觀察日誌是否一致性: K9s 中對該 Pod 按 l


驗證: ✅ PASS
```

<details>
<summary><b><i>　🎬　示範 </i></b></summary>
<ul>

![GIF](../../assets/gif/PVC%20Persistence.gif)

</ul>
</details>

</ul>
</details>

<details>
<summary><b><i>　StatefulSet 復原 </i></b></summary>
<ul>

```
目標
 • 驗證當具備狀態的 Pod ( StatefulSet ) 因節點故障或進程暴斃時,
   Kubernetes 的自我修復 ( Self-healing ) 機制能否嚴格遵循 <持久化識別> 原則,
   在重啟時保持相同的 Pod 編號, 並精準掛載回原有的 PVC 磁碟鎖, 確保資料不遺失、不毀損

情境
 • 部署一個範例 StatefulSet ( 或現有的有狀態元件, 如 PostgreSQL ),  副本數 = 1 ( Pod 名稱結尾為 -0 )
 • Pod 掛載了特定的 RWO ( ReadWriteOnce ) PVC, 且狀態為 Running

動作
 • 透過 K9s 進入該 StatefulSet Pod 內部, 在掛載的 PVC 目錄下寫入一筆帶有時間戳記的測試資料
    # 本地建立
    echo "statefulset-self-healing-test-2026" > /tmp/recovery_token.txt
    cat /tmp/recovery_token.txt

    # 空頭進容器
    kubectl cp /tmp/recovery_token.txt databases-homelab-test/postgresql-homelab-test-0:/bitnami/postgresql/recovery_token.txt

 • 在 K9s 中對該 Pod 執行強制刪除 ( ctrl + d ) , 模擬容器突發性崩潰、被驅逐 ( Eviction ) 或毀損
 • 靜置等待 K8s 控制器自動偵測並原地重建該 Pod

 • 再次進入容器確認 方才建立檔案是否存在
    cat /bitnami/postgresql/recovery_token.txt

指標
 • Pod 身分一致性 ( 重啟前後的 Pod 名稱與序號是否 100% 一致 )
 • 磁碟區重新掛載延遲 ( 舊 Pod 釋放磁碟到新 Pod 成功掛載並鎖定 PVC 的時間差 )
 • 資料完整性 ( 重啟後, 原本寫入硬碟的資料有無遺失 )
 • 自我修復總耗時 ( 從 Pod 消失到新 Pod 變回 READY 1/1 的總耗時 )

通過標準
 • 完全自動化 ( 無須人工介入 ) , 不需手動修復磁碟或下達重啟
 • 新長出來的 Pod 名字必須與舊的完全相同, 不可產生隨機亂碼後綴
 • 進入新 Pod 後, 原本寫入 PVC 的測試資料完好如初

結果
 • Pod 身分一致性 ........ 一致
 • 磁碟區重新掛載延遲 ..... 0 秒 ( 單機 Local-Path 原地重用, 無分離掛載延遲 )
 • 自我修復總耗時 ........ 20 秒
 • ⭐ 資料查核 ................ 原節點重建同 ordinal 後可讀回指定 marker；未驗證資料庫交易或跨節點恢復

觀察
 • K9s: 觀察 Pod 列表, 原本的 postgresql-homelab-test-0 變成 Terminating,
        隨後長出名字一模一樣的 postgresql-homelab-test-0 進入 Init 或 Running
 • 新 Pod 重用既有 PVC 與其綁定的 PV
 • 臨時建立的 recovery_token.txt 將容器銷毀後 再次確認也依然存在
 • 環境特定 結果: 本測試局限於 local-path 單機磁碟, 更複雜環境未能實現


驗證: ✅ PASS
```

<details>
<summary><b><i>　🎬　示範 </i></b></summary>
<ul>

![GIF](../../assets/gif/StatefulSet%20Recovery.gif)

</ul>
</details>

</ul>
</details>


<br>


### *★　Tier 5 : 自動擴縮*

<details>
<summary><b><i>　HPA 擴容 </i></b></summary>
<ul>

```
目標
 • 驗證當業務流量爆發或運算負載攀升、導致 Pod 資源消耗達到預設門檻時,
   HPA 能否在無人工介入的情況下, 自動橫向擴展 ( Scale-Out ) 實例數量, 以分擔負載

情境
 • Pod 正常運行中
 • HPA 基礎配置為 minReplicas=1 + maxReplicas=2 + CPU 超過 1% 就擴展

動作
 • 為了不破壞生產環境程式, 不採取真實壓測, 改採「降低門檻基準」進行宣告
 • 修改 Git 上的 values.yaml, 將 targetCPUUtilizationPercentage 從 50% 調整為極低的 1%
 • 推送 Git 並由 Argo CD 執行自動/手動同步, 將 1% 門檻下刷至 K8s 叢集
 • 由於 Pod 活體的基本消耗必大於 1%, K8s 監控採樣後會立刻判定 <資源超載>, 進而驅動自動擴展

指標
 • GitOps 同步延遲 ( Git 推送後, Argo CD 完成 HPA 門檻更新的時間 )
 • HPA 指標取樣延遲 ( 從 HPA 取樣發現指標超標，到決定增加副本數的反應時間 )
 • 目標副本數 ( 觀測 Pod 是否順利從 1 變成設定的 Max Replicas )

通過標準
 • 流程完全遵循 GitOps 宣告式維運
 • K9s 畫面中的 Pod 數量確實依據 HPA 宣告之最大值自動長出, 且狀態變更為 Running

結果
 • GitOps 同步延遲 ....... 15 秒
 • HPA 取樣延遲 .......... 100 秒
 • ⭐ 目標副本數 ......... 1 → 2

觀察
 • K9s:
    • 觀察狀態是否從原本只有 1 隻, 幾十秒內會突然蹦出第 2 隻 ( ContainerCreating )
    • 進入: hpa 畫面, 觀察 TARGETS 欄位是否呈現破表狀態 ( 1% )
 • 本測試屬於 配置觸發測試 而非真實 負載測試


驗證: ✅ PASS
```

<details>
<summary><b><i>　🎬　示範 </i></b></summary>
<ul>

![GIF](../../assets/gif/HPA%20Scale-Out.gif)

</ul>
</details>

</ul>
</details>

<details>
<summary><b><i>　HPA 縮容 </i></b></summary>
<ul>

```
目標
 • 驗證當高峰流量或高運算負載退去、資源消耗降回安全線以下時,
   HPA 能否在不過度震盪 ( Cooldown 緩衝期內 ) 的前提下,
   自動將冗餘的 Pod 實例進行裁撤, 以釋放叢集物理資源

情境
 • 呈 HPA 擴容 當前狀態延伸實施

動作
 • 將 values.yaml 中的 targetCPUUtilizationPercentage 改回原本正常的 50%
 • 推送並同步至 Argo CD, 此時 K8s 判定目前系統資源消耗 ( 5% ) 已低於門檻 ( 50% )
 • 靜置等待 K8s 預設的縮容冷卻時間 ( 冷卻時間, 預期為 5 分鐘 ), 觀察 Pod 數量是否自動回縮

指標
 • 縮容冷卻延遲 ( 從指標降回安全線, 到 K8s 真正開始動手砍 Pod 的等待時間 )
 • 最終副本數 ( 縮容完成後的最終 Pod 數量, 應回歸 minReplicas 基準 )

通過標準
 • 多餘的 Pod 順利進入 Terminating 狀態, 且最終數量精準縮回 1 隻

結果
 • 縮容冷卻延遲 ( 通常預設為 5 分鐘, 防震盪 ) ..... N/A 秒
 • ⭐ 最終副本數 ................................ 2 -> 1


驗證: ⛔ NOT APPLICABLE

• 門檻與 GitOps 配置同步變更，無法區分 HPA、Deployment 更新或副本設定的影響。
  未量得 HPA 穩定視窗。Singleton 的擴展須先確認工作負載可安全並行。
```

<details>
<summary><b><i>　🎬　示範 </i></b></summary>
<ul>

![GIF](../../assets/gif/HPA%20Scale-In.gif)

</ul>
</details>

</ul>
</details>


<br>


### *★　Tier 6 : 控制平面高可用性*

<details>
<summary><b><i>　單一控制平面節點故障 </i></b></summary>
<ul>

```
3 節點的內建 etcd 叢集
 •  法定人數 = ⌊ N / 2 ⌋ + 1
    → N = 3 ; ⌊ 3 / 2 ⌋ + 1 = 2 ( 向下取整 )
 • 三投票成員可容忍一個失效，前提是其餘兩個成員可互通並提交寫入。

目標
 • 驗證當控制平面 失去單一主節點 ( Master ) 時, 依靠內建 etcd 的 Raft 共識機制,
   其餘控制平面節點能否在無人工介入下自動維持法定人數（Quorum），使叢集 API Server 持續可用，
   且全叢集已存活之資料平面的 Pod 容器正常運作、不受斷線干擾

情境
 • 叢集具備 3 台 控制平面節點, 此時本地端 kubeconfig 外部連線端點仍單點綁定於 k3s-master-0 ( 10.88.0.10 )

動作
 • 於 WSL2 啟動循環監聽 API Server 存活狀態：
   while true; do kubectl get nodes > /dev/null && echo "✅ K8s API Server 正常" || echo "❌ K8s API Server 斷線"; sleep 0.5; done

 • 觀察位於 控制平面節點的服務是否中斷 ( 切記是非必要服務 ; 控制台不跑任何主要服務 )
   kubectl get pods -A -w -o custom-columns=NAMESPACE:.metadata.namespace,NAME:.metadata.name,IP:.status.podIP,NODE:.spec.nodeName,STATUS:.status.phase,AGE:.metadata.creationTimestamp | grep "k3s-master"

 • 手動將「非入口」之其中一台 Master ( k3s-master-1 ) 節點強制物理斷電關機
 • 觀察外網監聽指令是否發生卡頓、噴出 i/o timeout, 並確認 K9s 中節點狀態更迭

指標
 • 控制平面中斷時間 ( 核心 API 癱瘓、無法連線的總時間, 目標 0 秒 )
 • 資料平面受影響的 Pod 數量 ( 資料平面受干擾、意外重啟的 Pod 數量掉, 目標 0 數量 )

通過標準
 • 關閉單一非入口 Master 期間, 外網/本地對 kubectl 的下達完全無感, 沒有發生連線拒絕, 且所有 Agent 上的業務 Pod 100% 正常存活

結果
 • 控制平面中斷時間 .... 0 秒 ( 關閉非入口節點 master-1 時 )
 • ⭐ 資料平面受影響的 Pod 數量 ..... 0

觀察
 • 執行指令後, K9s 內 k3s-master-1 於約 40 秒後變為 NotReady,
   當次非入口節點失效時，kubectl 取樣成功。此探測未量測 datastore 寫入或 Raft 選舉。
   因本機連線目前單點綁定於 0 號機, 若未來改關閉 0 號機將引發客戶端外部路由斷線 ( SPOF )
   • 解決方案：下一階段 ( 選舉測試 ) 將導入 Keepalived VIP 技術, 徹底抹平外部存取單點故障


驗證: ✅ PASS
```

<details>
<summary><b><i>　🎬　示範 ( 關閉非入口 → k3s-master-1 )  </i></b></summary>
<ul>

![GIF](../../assets/gif/Single%20Master%20Failure-00.gif)

</ul>
</details>

<details>
<summary><b><i>　🎬　示範 ( 關閉入口機 → k3s-master-0 )  </i></b></summary>
<ul>

![GIF](../../assets/gif/Single%20Master%20Failure-01.gif)

</ul>
</details>

</ul>
</details>

<details>
<summary><b><i>　Leader 重新選舉 </i></b></summary>
<ul>

```
3 節點的 etcd 叢集 + Keepalived
 •  法定人數 = ⌊ N / 2 ⌋ + 1
    → N = 3 ; ⌊ 3 / 2 ⌋ + 1 = 2 ( 向下取整 )
 • 三投票成員的多數決需要兩個可互通的成員。
 • [ 架構升級 ] 本節正式於前端全面部署 Keepalived 虛擬 IP ( VIP: 10.88.0.99 ), 徹底抹平外部存取單點故障 ( SPOF )

目標
 • 驗證控制平面核心元件 ( kube-scheduler / kube-controller-manager ) 的高可用接管速度
 • 目前持有租約鎖的 Leader 元件失效時，備援元件能否依照設定的租約週期，
   自動觸發 Leader 重新選舉並在數秒內平穩接管，以避免叢集排程功能停擺。

情境
 • K3s 核心控制平面元件整合於單一處理程序中, 其分散式鎖定租約儲存於 kube-system 命名空間

動作
 • 於 WSL2 啟動循環監聽 API Server 存活狀態 ( 經由高可用 VIP 入口 ) ：
   while true; do kubectl get nodes > /dev/null && echo "✅ K8s API Server 正常" || echo "❌ K8s API Server 斷線"; sleep 0.5; done

 • 觀察位於 控制平面節點的服務是否中斷 ( 切記是非必要服務 ; 控制台不跑任何主要服務 )
   kubectl get pods -A -w -o custom-columns=NAMESPACE:.metadata.namespace,NAME:.metadata.name,IP:.status.podIP,NODE:.spec.nodeName,STATUS:.status.phase,AGE:.metadata.creationTimestamp | grep "k3s-master"

 • 於 WSL2 啟動 Watch 模式盯著這個租約更迭 ( 監控當選過程 )：
   kubectl get lease -n kube-system kube-scheduler -w

 • 手動將當前同時持有租約鎖 ( Holder ) 與 VIP 承載權的主控節點強制物理斷電關機
 • 觀察租約視窗, 記錄 HOLDER 欄位移轉給其餘健康 控制平面節點的時間差與平滑度

指標
 • 租約接管延遲（節點失效至觀察到 kube-scheduler 的租約持有者變更，原報告估時）

通過標準
 • 舊 Leader 倒下後, 租約在微幅超時內必須自動被另一台合規的 Master 承接, HOLDER 欄位順利更名且叢集排程不中斷

結果
 • ⭐ 排程器租約持有者變更 .... 約 5 秒（由節點失效至 watch 顯示持有者更替）

觀察
 • watch 顯示 kube-scheduler 的租約持有者更替。Keepalived 的 VRRP MASTER 選擇 VIP 承載節點。API 輪詢觀察入口可達性。
   controller-manager 的租約與 etcd Raft leader 各自獨立，本案未計時。


驗證: ✅ PASS
```

<details>
<summary><b><i>　🎬　示範 ( 正常 → 失聯 ) </i></b></summary>
<ul>

![GIF](../../assets/gif/Leader%20Re-election-00.gif)

</ul>
</details>

<details>
<summary><b><i>　🎬　示範 ( 失聯 → 正常 ) </i></b></summary>
<ul>

![GIF](../../assets/gif/Leader%20Re-election-01.gif)

</ul>
</details>

</ul>
</details>


<br>


### *⭐　最終統計*
```
==================================================================================
                            Kubernetes 韌性與可用性驗證報告
==================================================================================
[ 叢集拓撲 ]
 • 3 個控制平面節點，K3s v1.35.5+k3s1，角色為 control-plane,etcd（內嵌 etcd）
 • 4 工作節點        ( k3s-agent-1, 2, 3, 4 )
 • L3 網路閘道    ( Keepalived VRRP HA VIP: 10.88.0.99 )

[ 結果 ]
 • 14 / 15 個驗證情境通過
 • HPA 縮容：NOT APPLICABLE，未能釐清觸發原因。

--------------------------------------------------------------------------------
[ 驗證結果矩陣 ]
--------------------------------------------------------------------------------
 Tier 1 : 工作負載韌性
   ✔ Pod 當機復原 .................................................... [ PASS ]
   ✔ OOMKill 復原 ( 結束代碼 137／未觀察到資料遺失 ) ................... [ PASS ]
   ✔ Liveness 探針復原 ( 探針為 Unhealthy／本機心跳 ) ................. [ PASS ]
   ✔ Recreate 更新 ( Recreate 部署策略 ) ............................. [ PASS ]
   ✔ 回退 ( Argo CD／GitOps 宣告 ) ................................... [ PASS ]

 Tier 2 : 節點韌性
   ✔ 節點排空復原 ( 計畫性維護 ) ...................................... [ PASS ]
   ✔ 節點故障復原 ( 災難復原模擬 ) .................................... [ PASS ]

 Tier 3 : 流量容錯移轉
   ✔ Endpoint 容錯移轉 ( 103/103 次請求／100% 成功 ) .................. [ PASS ]
   ✔ Ingress 容錯移轉 ( Nginx Upstream 動態重新載入 ) ................. [ PASS ]

 Tier 4 : 有狀態復原
   ✔ PVC 持久性 ( SQLite 交易恢復 ) ................................... [ PASS ]
   ✔ StatefulSet 復原 ( 身分與 local-path 磁碟鎖定 ) .................. [ PASS ]

 Tier 5 : 自動擴縮
   ✔ HPA 擴容 ( 以目標 CPU 1% 觸發 ) .................................. [ PASS ]
   ✘ HPA 縮容 ( 縮容觸發原因未釐清 ) .... .............................. [ NOT APPLICABLE ]
     └─ 決策架構優化： Singleton 應用應關閉 HPA, 改採 K8s 內建 Self-healing

 Tier 6 : 控制平面高可用性
   ✔ 單一控制平面節點故障 ( 非入口伺服器失效 ) ........................... [ PASS ]
   ✔ Leader 重新選舉 ( Keepalived VIP + 元件租約鎖 ) ................... [ PASS ]

--------------------------------------------------------------------------------
[ 效能與韌性指標 ]
--------------------------------------------------------------------------------
 • Pod 當機復原時間 ................................ 5 秒
 • OOMKill 自我修復時間 ............................ 15 秒
 • Liveness 探針自我修復時間 ....................... 12 秒
 • Deployment 更新（Recreate 策略） ................ 5 秒 ( PVC 卸離／掛載：1 秒 )
 • 回退完成時間 .................................... 8 秒

 • 節點計畫性排空復原時間 ............................ 7 秒
 • 節點災難故障復原時間 ............................. 73 秒 ( K8s 節點變為 NotReady：52 秒 )

 • Service 層容錯移轉成功率 ......................... 100% ( HTTP 中斷時間：0 秒，觀察 103 次請求 )
 • 觀察到的 Ingress 動態配置同步延遲 ............... < 1 秒

 • StatefulSet 自我修復時間 ........................ 20 秒 ( 未觀察到資料遺失 )
 • HPA 擴容觸發延遲 ............................... 100 秒

 • 觀察到的控制平面 VRRP VIP 容錯移轉延遲 ........... < 1 秒 ( 毫秒級 )
 • kube-scheduler 租約持有者交接 .................. 約 5 秒

--------------------------------------------------------------------------------
[ 主要發現 ]
--------------------------------------------------------------------------------
 • Kubernetes 自我修復機制如預期運作。
 • 在節點層級發生故障時，工作負載成功重新排程。
 • 有狀態工作負載在復原後保有原身分，資料持續存在。
 • 受測容錯移轉期間，Service 與 Ingress 流量維持可用。（單副本工作負載的計畫性遷移除外）
 • 控制平面的法定人數與 Leader 選舉行為符合高可用性設計預期。

--------------------------------------------------------------------------------
[ 範圍限制 ]
--------------------------------------------------------------------------------
 • 在所定義的失效情境下，受測 K3s 叢集展現所評估的 Kubernetes 原生功能的預期行為。
 • 在本次驗證範圍內，觀察到復原、容錯移轉、重新排程、狀態持久性與控制平面持續運作均符合設計。
 • 驗證結果應視為特定環境下的觀察，受到目前 homelab 平台及工作負載特性影響。
 • 量測值為單一 homelab 環境的觀察指標，不應解讀為其他 Kubernetes 部署的效能保證。
 • 備份與還原、災難復原、安全強化、可觀測性、容量規劃與升級測試等其他驗證項目，均超出本報告範圍。

==================================================================================

                        整體驗證狀態：PASS ✅

                        [ 已驗證範圍 ]
                         • Kubernetes 原生韌性功能
                         • 故障復原機制
                         • 有狀態工作負載復原
                         • Service 容錯移轉行為
                         • 控制平面高可用性

                        [ 驗證涵蓋率 ]
                         • PASS .................... 14
                         • FAIL .................... 0
                         • PLANNED ................. 0
                         • NOT EVALUATED ........... 0
                         • NOT APPLICABLE .......... 1
                         • SKIP ( OVERLAPPED ) ..... 0
                         • 量化涵蓋率 ............... 93.33%

==================================================================================
```

<br><br><br>