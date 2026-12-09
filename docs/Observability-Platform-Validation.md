## *⭐ Observability Platform Validation : Injected Request Latency ⭐*

<br>

### *A.　Scenario & Objective*

```
情境與驗證目標
 • FastAPI 管理端點注入應用層延遲，模擬 HTTP 200 下的慢請求。
 • Grafana Alerting 每 10 秒以 Loki LogQL 查詢 30 秒視窗中的 latency_alert，透過通知路徑送至 Telegram。
 • 以 Metrics 觀察趨勢，透過日誌 Trace ID 查詢 Tempo，辨識 fault_injection_delay。
 • 操作者解除注入後，觀察指標變化與 Resolved 通知。
```

<br>

### *B.　Diagnostic Flow*
> *Read from Top to Bottom ↓ | Arrows Indicate the Course of Events | Phase-aligned RCA Pipeline*

```mermaid
sequenceDiagram
    autonumber
    participant U as Engineer / On-Call
    participant F as FastAPI ( App )
    participant S as SQLite ( DB )
    participant P as Prometheus
    participant G as Grafana
    participant L as Loki
    participant TP as Tempo
    participant TG as Telegram Bot

    Note over F, S: Phase 1 : 基準建立與環境部署
    U->>F: 初始化管道與部署 FastAPI 監控配置
    F->>S: 建立資料庫連線並透過 load-test 維持背景流量基準

    Note over P, TG: Phase 2 : 故障注入與自動化偵測
    U->>F: 注入 2 秒延遲
    G->>L: 評估 LogQL 規則
    G->>TG: 路由 Firing 通知
    TG-->>U: 工程師被動接收 [ Firing ] 警報通知

    Note over U, TP: Phase 3 : 訊號關聯與根因定位
    U->>G: 開啟 Dashboard ( 觀察到延遲熱圖與 P95/P99 異常 )
    G->>L: 檢視結構化日誌 ( 發現雖回傳 HTTP 200，但內部觸發 latency_alert )
    L-->>G: 讀取日誌 Trace ID
    G->>TP: 單鍵跳轉至 Tempo ( 載入分散式追蹤 )
    TP-->>G: 渲染 Flame Graph ( 火焰圖 )
    Note right of G: 定位 fault_injection_delay span

    Note over U, P: Phase 4 : 修復與指標收斂
    U->>F: GET /admin/remove-inject
    G->>L: 再次評估告警規則
    G->>TG: 路由 Resolved 通知
    TG-->>U: 收到 [ Resolved ] 通知
```

<br><br>

#### *★　Phase 1 : Baseline Setup & Environment Provisioning*
> *本階段建立系統正常運行時的基準線 ( Baseline )，配置 Kubernetes 服務發現 ( Service Discovery ) 機制，<br>並確保可觀測性數據管道 ( Data Pipeline ) 的動態擷取正常。*

<details>
<summary><b><i>　1.1.　Testing-Startup </i></b></summary>
<ul>

```
 # 腳本權限初始化 
 chmod 755 ./sh_scripts/xxx.sh
 
 • 1. 初始化 K3s 叢集內部觀測性監控管道 ( Prometheus + Loki + Tempo )
   make open-pipeline
   
   * 監控管道資源一鍵回收清理 ( 釋放背景進程與併發連線 )
     make kill-pipeline
   
 • 2. 啟動高效能異步 FastAPI 服務 ( 內嵌 OpenTelemetry SDK 與 Prometheus Exporter )
   python3 -m uvicorn src.scripts.observational_simulation.api:app --host 0.0.0.0 --port 8000 --reload
   
   * 啟動持久化資料庫連線監控 ( 觀察 SQLite 併發控制與 Session 延遲特徵 )
     python3 conn.py
     
 • 3. 動態負載模擬：每 0.5 秒發送定時請求，建立穩定的背景流量基準線
   make load-test
   
 • 4. 驗證 Prometheus 內建標準 Metrics Endpoint 暴露狀態
   curl -v http://127.0.0.1:8000/metrics
   
 • 5. 將 FastAPI 監控配置動態部署至 Kubernetes 叢集 ( 建立 ServiceMonitor 自定義資源 )
   kubectl apply -f ./archive/test/fastapi-monitor.yaml
   
   * 資源解除部署
     kubectl delete -f ./archive/test/fastapi-monitor.yaml
   
   * 驗證自定義資源 ( CRD ) 狀態確認
     kubectl get servicemonitor -n observability-homelab-test
 
   * 驗證 Prometheus 服務發現 ( Service Discovery ) 目標抓取狀態
     curl -v http://127.0.0.1:9090/targets
     curl -v http://127.0.0.1:9090/graph
   
   * 驗證 Tempo 遙測數據 ( OTLP gRPC/HTTP Endpoint ) 監聽狀態
     curl -v http://127.0.0.1:4317/v1/traces
   
   * 驗證 Loki 日誌聚合引擎標籤索引 ( Label Indexing ) 存活狀態
     curl -v http://127.0.0.1:3100/loki/api/v1/labels
     
   * 提取並驗證工作負載 ( Pod ) 核心標籤元數據
     kubectl get pod -n observability-homelab-test -l app.kubernetes.io/name=fastapi -o jsonpath='{.items[0].metadata.labels}'

   * 應用程式存活探針 ( Liveness / Readiness ) 狀態檢查
     curl -X GET "http://127.0.0.1:8000/health"
```

</ul>
</details>

<details>
<summary><b><i>　1.2.　Pre-Incident </i></b></summary>
<ul>

```
 • 監控指標與效能度量驗證：
   - 即時請求延遲分佈熱圖 ( Latency Distribution Heatmap )：確認服務初期呈現高密度低延遲區塊。
   - 飽和度與資源吞吐量 ( Saturation & Throughput )：API 請求資源處於健康區間。
   
 • Alerting UI 審查：告警引擎狀態為綠色 ( Inactive / Normal )，無任何待觸發之異常閾值。
```

![PNG](../assets/png/alerting-phase1_00.png)
![PNG](../assets/png/alerting-phase1_01.png)

</ul>
</details>

<br>

#### *★　Phase 2 : Incident Simulation & Detection*
> *本階段透過模擬真實環境中的 I/O 阻斷或外部依賴逾時，觸發系統內部的自動化告警機制，<br>並示範指標到日誌的多維度訊號關聯分析。*

<details>
<summary><b><i>　2.1.　Automated Anomaly Detection </i></b></summary>
<ul>

```
 • Grafana 透過 Loki LogQL 偵測慢請求日誌。
 • 管理端點設定注入延遲 2 秒。
   curl -X POST "http://127.0.0.1:8000/admin/inject-fault?duration_seconds=2"
   
 • 觀察 Grafana 規則進入 Firing 並收到 Telegram 通知。
```

![PNG](../assets/png/alerting-phase2_00.png)
![PNG](../assets/png/alerting-phase2_01.png)

</ul>
</details>

<details>
<summary><b><i>　2.2.　Cross-Signal Correlation </i></b></summary>
<ul>

```  
 • 診斷行為：展示系統透過 時間序列指標異常 作為進入點，快速下鑽 ( Drill-down ) 至對應時間軸之結構化日誌。
 
 • 診斷發現：
    • P95/P99 延遲從常態的 5-20ms 瞬間飆升至 2,000ms+
    • 痛點識別：由於此高延遲情境屬於非中斷型故障，API 回應狀態碼依然維持 HTTP 200。
      此類隱性效能退化 ( Silent Performance Degradation ) 傳統的 HTTP 狀態碼監控無法察覺，
      必須依賴 Latency Metrics 與日誌層級的 latency_alert 關鍵字告警來捕捉。
```

![PNG](../assets/png/alerting-phase2_02.png)

</ul>
</details>

<br>

#### *★　Phase 3 : Tracing & Deep Root Cause Analysis*
> *本階段利用 OpenTelemetry 的 Trace Context Propagation ( 追蹤上下文傳遞 ) 技術，<br>實現從日誌單鍵無縫跳轉至分散式追蹤火焰圖，精確定位應用程式內部的效能瓶頸點。*

<details>
<summary><b><i>　3.1.　Tempo Tracing </i></b></summary>
<ul>

```
 • 診斷行為：透過火焰圖 ( Flame Graph ) 與 Span 階層結構視覺化，分析單次呼叫的生命週期。
 
 • 所附 Tempo trace 為 2.08 秒，fault_injection_delay 約 2 秒；
   INSERT、SELECT 分別為 236.08 µs、117.39 µs。此案例定位到應用層注入的等待時間。
```

![PNG](../assets/png/alerting-phase3_00.png)
![PNG](../assets/png/alerting-phase3_01.png)

> Technical Review Note（09-02、09-03）請求表與 Tempo 截圖的 Trace ID 不同。
> 當次執行 SHA 未收錄，歷史 2.01 秒／99.8% 的配對需同一 Trace ID 的原始 span 資料。


</ul>
</details>

<br>

#### *★　Phase 4 : Remediation Action & Metric Convergence*
> *本階段執行故障排除，並驗證監控指標與熱圖的收斂速度，<br>確保告警管道具備正確的自動復原 ( Resolve ) 狀態通知。*

<details>
<summary><b><i>　4.1.　Post-Incident </i></b></summary>
<ul>

```
 • 操作者呼叫管理 API 解除故障注入。
   curl -X GET "http://127.0.0.1:8000/admin/remove-inject"
   
 • 觀察熱圖分布變化並收到 Resolved 通知。吞吐量恢復需同窗 requests/s 驗證。
```

![PNG](../assets/png/alerting-phase4_00.png)
![PNG](../assets/png/alerting-phase4_01.png)

</ul>
</details>

<br><br>

### *C.　End-to-End RCA Pipeline Statistics*

#### *[🎬　Demo Video](https://drive.google.com/file/d/1c4Una19CtaNZ09phAXH8quAlsWBEGjel/view?usp=sharing)*

| **Phase** | **Metric** | **Definition** | **Time<br>Measurement** |
|:--|:--:|:--|--:|
| *Detection* | *單次區間* | *注入至發出通知* | *40 sec* |
| *Diagnosis* | *單次區間* | *收到告警至 Tempo 定位* | *5 sec* |
| *Recovery* | *單次區間* | *人工解除至指標恢復* | *40 sec* |
| *Total* | *分段加總* | *三段報告值之和* | *85 sec* |

<br><br><br>