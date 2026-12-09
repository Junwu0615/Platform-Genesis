## *⭐ 可觀測性平台驗證：注入請求延遲 ⭐*

<br>

### *A.　情境與驗證目標*

```
情境與驗證目標
 • FastAPI 管理端點注入應用層延遲，模擬 HTTP 200 下的慢請求。
 • Grafana Alerting 每 10 秒以 Loki LogQL 查詢 30 秒視窗中的 latency_alert，透過通知路徑送至 Telegram。
 • 以指標觀察趨勢，透過日誌中的 Trace ID 查詢 Tempo，辨識 fault_injection_delay。
 • 操作者解除注入後，觀察指標變化與 Resolved 通知。
```

<br>

### *B.　診斷流程*
> *由上往下閱讀 ↓｜箭頭表示事件順序｜根因分析流程依階段排列*

```mermaid
sequenceDiagram
    autonumber
    participant U as 工程師／值班人員
    participant F as FastAPI（應用程式）
    participant S as SQLite（資料庫）
    participant P as Prometheus
    participant G as Grafana
    participant L as Loki
    participant TP as Tempo
    participant TG as Telegram 機器人

    Note over F, S: 階段 1：建立基準與部署環境
    U->>F: 初始化管道與部署 FastAPI 監控設定
    F->>S: 建立資料庫連線並透過 load-test 維持背景流量基準

    Note over P, TG: 階段 2：故障注入與自動偵測
    U->>F: 注入 2 秒延遲
    G->>L: 評估 LogQL 規則
    G->>TG: 路由 Firing 通知
    TG-->>U: 工程師被動接收 [ Firing ] 告警通知

    Note over U, TP: 階段 3：訊號關聯與根因定位
    U->>G: 開啟儀表板（觀察到延遲熱圖與 P95/P99 異常）
    G->>L: 檢視結構化日誌 ( 發現雖回傳 HTTP 200，但內部觸發 latency_alert )
    L-->>G: 讀取日誌 Trace ID
    G->>TP: 一鍵切換至 Tempo ( 載入分散式追蹤 )
    TP-->>G: 顯示火焰圖
    Note right of G: 定位 fault_injection_delay span

    Note over U, P: 階段 4：修復與指標收斂
    U->>F: GET /admin/remove-inject
    G->>L: 再次評估告警規則
    G->>TG: 路由 Resolved 通知
    TG-->>U: 收到 [ Resolved ] 通知
```

<br><br>

#### *★　階段 1：建立基準與佈建環境*
> *本階段建立系統正常運作時的基準，設定 Kubernetes 服務發現機制，<br>並確認可觀測性資料管道能正常動態擷取資料。*

<details>
<summary><b><i>　1.1.　啟動測試 </i></b></summary>
<ul>

```
 # 腳本權限初始化 
 chmod 755 ./sh_scripts/xxx.sh

 • 1. 初始化 K3s 叢集內部的可觀測性管道 ( Prometheus + Loki + Tempo )
   make open-pipeline

   * 監控管道資源一鍵回收清理 ( 釋放背景程序與併發連線 )
     make kill-pipeline

 • 2. 啟動高效能非同步 FastAPI 服務 ( 內嵌 OpenTelemetry SDK 與 Prometheus Exporter )
   python3 -m uvicorn src.scripts.observational_simulation.api:app --host 0.0.0.0 --port 8000 --reload

   * 啟動持久化資料庫連線監控 ( 觀察 SQLite 併發控制與 Session 延遲特徵 )
     python3 conn.py

 • 3. 動態負載模擬：每 0.5 秒送出定時請求，建立穩定的背景流量基準線
   make load-test

 • 4. 驗證 Prometheus 內建標準 指標端點的開放狀態
   curl -v http://127.0.0.1:8000/metrics

 • 5. 將 FastAPI 監控設定動態部署至 Kubernetes 叢集 ( 建立 ServiceMonitor 自訂資源 )
   kubectl apply -f ./archive/test/fastapi-monitor.yaml

   * 資源解除部署
     kubectl delete -f ./archive/test/fastapi-monitor.yaml

   * 查核自訂資源（CRD）狀態
     kubectl get servicemonitor -n observability-homelab-test

   * 驗證 Prometheus 服務發現 目標擷取狀態
     curl -v http://127.0.0.1:9090/targets
     curl -v http://127.0.0.1:9090/graph

   * 驗證 Tempo 遙測資料 ( OTLP gRPC/HTTP Endpoint ) 監聽狀態
     curl -v http://127.0.0.1:4317/v1/traces

   * 驗證 Loki 日誌聚合引擎標籤索引 存活狀態
     curl -v http://127.0.0.1:3100/loki/api/v1/labels

   * 提取並驗證工作負載 ( Pod ) 核心標籤中繼資料
     kubectl get pod -n observability-homelab-test -l app.kubernetes.io/name=fastapi -o jsonpath='{.items[0].metadata.labels}'

   * 應用程式存活探針 ( Liveness / Readiness ) 狀態檢查
     curl -X GET "http://127.0.0.1:8000/health"
```

</ul>
</details>

<details>
<summary><b><i>　1.2.　事件前狀態 </i></b></summary>
<ul>

```
 • 監控指標與效能度量驗證：
   - 即時請求延遲分布熱圖 ( Latency Distribution Heatmap )：確認服務初期呈現高密度低延遲區塊。
   - 飽和度與資源吞吐量 ( Saturation & Throughput )：API 請求資源處於健康區間。

 • 檢查告警介面：告警引擎狀態為綠色 ( Inactive / Normal )，無任何待觸發之異常門檻。
```

![PNG](../../assets/png/alerting-phase1_00.png)
![PNG](../../assets/png/alerting-phase1_01.png)

</ul>
</details>

<br>

#### *★　階段 2：事件模擬與偵測*
> *本階段透過模擬真實環境中的 I/O 阻斷或外部依賴逾時，觸發系統內部的自動化告警機制，<br>並示範指標到日誌的多維度訊號關聯分析。*

<details>
<summary><b><i>　2.1.　自動異常偵測 </i></b></summary>
<ul>

```
 • Grafana 透過 Loki LogQL 偵測慢請求日誌。
 • 管理端點設定注入延遲 2 秒。
   curl -X POST "http://127.0.0.1:8000/admin/inject-fault?duration_seconds=2"

 • 觀察 Grafana 規則進入 Firing 並收到 Telegram 通知。
```

![PNG](../../assets/png/alerting-phase2_00.png)
![PNG](../../assets/png/alerting-phase2_01.png)

</ul>
</details>

<details>
<summary><b><i>　2.2.　跨訊號關聯 </i></b></summary>
<ul>

```
 • 診斷行為：展示系統透過 時間序列指標異常 作為進入點，快速深入檢視 至對應時間軸之結構化日誌。

 • 診斷發現：
    • P95/P99 延遲從常態的 5-20ms 瞬間飆升至 2,000ms+
    • 問題辨識：由於此高延遲情境屬於非中斷型故障，API 回應狀態碼依然維持 HTTP 200。
      此類隱性效能退化 ( Silent Performance Degradation ) 傳統的 HTTP 狀態碼監控無法察覺，
      必須依賴 延遲指標 與日誌層級的 latency_alert 關鍵字告警來捕捉。
```

![PNG](../../assets/png/alerting-phase2_02.png)

</ul>
</details>

<br>

#### *★　階段 3：分散式追蹤與深入根因分析*
> *本階段利用 OpenTelemetry 的 追蹤上下文傳遞 技術，<br>實現從日誌一鍵切換至分散式追蹤火焰圖，精確定位應用程式內部的效能瓶頸點。*

<details>
<summary><b><i>　3.1.　Tempo 追蹤 </i></b></summary>
<ul>

```
 • 診斷行為：透過火焰圖 與 Span 階層結構視覺化，分析單次呼叫的生命週期。

 • 所附 Tempo trace 為 2.08 秒，fault_injection_delay 約 2 秒；
   INSERT、SELECT 分別為 236.08 µs、117.39 µs。此案例定位到應用層注入的等待時間。
```

![PNG](../../assets/png/alerting-phase3_00.png)
![PNG](../../assets/png/alerting-phase3_01.png)

> 技術審查註記（09-02、09-03）請求表與 Tempo 截圖的 Trace ID 不同。
> 當次執行 SHA 未收錄，歷史 2.01 秒／99.8% 的配對需同一 Trace ID 的原始 span 資料。


</ul>
</details>

<br>

#### *★　階段 4：修復操作與指標收斂*
> *本階段執行故障排除，並驗證監控指標與熱圖的收斂速度，<br>確保告警管道具備正確的自動復原 ( Resolve ) 狀態通知。*

<details>
<summary><b><i>　4.1.　事件後狀態 </i></b></summary>
<ul>

```
 • 操作者呼叫管理 API 解除故障注入。
   curl -X GET "http://127.0.0.1:8000/admin/remove-inject"

 • 觀察熱圖分布變化並收到 Resolved 通知。吞吐量恢復需同窗 requests/s 驗證。
```

![PNG](../../assets/png/alerting-phase4_00.png)
![PNG](../../assets/png/alerting-phase4_01.png)

</ul>
</details>

<br><br>

### *C.　端到端根因分析流程統計*

#### *[🎬　示範影片](https://drive.google.com/file/d/1c4Una19CtaNZ09phAXH8quAlsWBEGjel/view?usp=sharing)*

| **階段** | **量測項目** | **定義** | **時間<br>量測** |
|:--|:--:|:--|--:|
| *偵測* | *單次區間* | *注入至發出通知* | *40 秒* |
| *診斷* | *單次區間* | *收到告警至 Tempo 定位* | *5 秒* |
| *恢復* | *單次區間* | *人工解除至指標恢復* | *40 秒* |
| *總計* | *分段加總* | *三段報告值之和* | *85 秒* |

<br><br><br>