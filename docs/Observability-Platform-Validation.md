## *⭐ Observability Platform Validation : Injected Request Latency ⭐*

<br>

### *A.　Scenario & Objective*

```
Scenario and Validation Objectives
 • Use a FastAPI admin endpoint to inject application-level latency and simulate slow requests that still return HTTP 200.
 • Grafana Alerting evaluates a Loki LogQL query every 10 seconds for latency_alert within a 30-second window and routes notifications to Telegram.
 • Use metrics to observe trends, then query Tempo with the Trace ID from the logs to identify fault_injection_delay.
 • After the operator removes the injected delay, observe the changes in metrics and the Resolved notification.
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

    Note over F, S: Phase 1: Baseline Setup and Environment Provisioning
    U->>F: Initialize the pipeline and deploy the FastAPI monitoring configuration
    F->>S: Open a database connection and use load-test to maintain baseline background traffic

    Note over P, TG: Phase 2: Fault Injection and Automated Detection
    U->>F: Inject a 2-second delay
    G->>L: Evaluate the LogQL rule
    G->>TG: Route the Firing notification
    TG-->>U: Deliver the [ Firing ] alert to the engineer

    Note over U, TP: Phase 3: Signal Correlation and Root Cause Isolation
    U->>G: Open the dashboard and observe anomalies in the latency heatmap and P95/P99
    G->>L: Inspect structured logs and find latency_alert despite the HTTP 200 response
    L-->>G: Read the Trace ID from the logs
    G->>TP: Open the distributed trace in Tempo directly from the log
    TP-->>G: Render the flame graph
    Note right of G: Identify the fault_injection_delay span

    Note over U, P: Phase 4: Remediation and Metric Convergence
    U->>F: GET /admin/remove-inject
    G->>L: Reevaluate the alert rule
    G->>TG: Route the Resolved notification
    TG-->>U: Receive the [ Resolved ] notification
```

<br><br>

#### *★　Phase 1 : Baseline Setup & Environment Provisioning*
> *Establish a baseline under normal operating conditions, configure Kubernetes service discovery,<br>and verify that the observability data pipeline collects data dynamically.*

<details>
<summary><b><i>　1.1.　Testing-Startup </i></b></summary>
<ul>

```
 # Set script permissions
 chmod 755 ./sh_scripts/xxx.sh
 
 • 1. Initialize the K3s observability pipeline ( Prometheus + Loki + Tempo )
   make open-pipeline
   
   * Tear down the monitoring pipeline in one step to release background processes and concurrent connections.
     make kill-pipeline
   
 • 2. Start the high-performance asynchronous FastAPI service with the OpenTelemetry SDK and Prometheus Exporter.
   python3 -m uvicorn src.scripts.observational_simulation.api:app --host 0.0.0.0 --port 8000 --reload
   
   * Start monitoring persistent database connections to observe SQLite concurrency control and session latency.
     python3 conn.py
     
 • 3. Simulate load by sending a request every 0.5 seconds to establish stable baseline traffic.
   make load-test
   
 • 4. Verify that the standard Prometheus metrics endpoint is exposed.
   curl -v http://127.0.0.1:8000/metrics
   
 • 5. Deploy the FastAPI monitoring configuration to Kubernetes by creating a ServiceMonitor custom resource.
   kubectl apply -f ./archive/test/fastapi-monitor.yaml
   
   * Remove the deployed resource.
     kubectl delete -f ./archive/test/fastapi-monitor.yaml
   
   * Check the status of the custom resource ( CRD ).
     kubectl get servicemonitor -n observability-homelab-test
 
   * Verify that Prometheus is scraping the service discovery targets.
     curl -v http://127.0.0.1:9090/targets
     curl -v http://127.0.0.1:9090/graph
   
   * Verify that the Tempo telemetry endpoint ( OTLP gRPC/HTTP ) is listening.
     curl -v http://127.0.0.1:4317/v1/traces
   
   * Verify that Loki's log aggregation label index is available.
     curl -v http://127.0.0.1:3100/loki/api/v1/labels
     
   * Retrieve and verify the workload's Pod label metadata.
     kubectl get pod -n observability-homelab-test -l app.kubernetes.io/name=fastapi -o jsonpath='{.items[0].metadata.labels}'

   * Check the application's liveness and readiness probe status.
     curl -X GET "http://127.0.0.1:8000/health"
```

</ul>
</details>

<details>
<summary><b><i>　1.2.　Pre-Incident </i></b></summary>
<ul>

```
 • Verify monitoring and performance metrics:
   - Latency distribution heatmap: Confirm a dense concentration of low-latency requests under baseline conditions.
   - Saturation and throughput: Resources serving API requests are within a healthy range.
   
 • Alerting UI: Verify that the engine shows a green Inactive / Normal state and no anomaly awaits alerting.
```

![PNG](../assets/png/alerting-phase1_00.png)
![PNG](../assets/png/alerting-phase1_01.png)

</ul>
</details>

<br>

#### *★　Phase 2 : Incident Simulation & Detection*
> *Simulate conditions such as I/O stalls or external dependency timeouts to trigger automated alerting,<br>then demonstrate how to correlate metrics with logs.*

<details>
<summary><b><i>　2.1.　Automated Anomaly Detection </i></b></summary>
<ul>

```
 • Grafana detects slow-request logs using Loki LogQL.
 • Configure a 2-second injected delay through the admin endpoint.
   curl -X POST "http://127.0.0.1:8000/admin/inject-fault?duration_seconds=2"
   
 • Observe the Grafana rule enter Firing and confirm receipt of the Telegram notification.
```

![PNG](../assets/png/alerting-phase2_00.png)
![PNG](../assets/png/alerting-phase2_01.png)

</ul>
</details>

<details>
<summary><b><i>　2.2.　Cross-Signal Correlation </i></b></summary>
<ul>

```  
 • Diagnosis: Use the time-series metric anomaly as the starting point, 
   then drill down to structured logs in the corresponding time window.
 
 • Findings:
    • P95/P99 latency rose from the usual 5–20 ms to 2,000+ ms.
    • The API continued to return HTTP 200 during this non-disruptive high-latency failure.
      HTTP status-code monitoring alone cannot detect this silent performance degradation.
      Detection relies on latency metrics and alerting on the latency_alert keyword in the logs.
```

![PNG](../assets/png/alerting-phase2_02.png)

</ul>
</details>

<br>

#### *★　Phase 3 : Tracing & Deep Root Cause Analysis*
> *Use OpenTelemetry trace context propagation to open the distributed trace flame graph directly from a log entry,<br>then pinpoint the performance bottleneck within the application.*

<details>
<summary><b><i>　3.1.　Tempo Tracing </i></b></summary>
<ul>

```
 • Diagnosis: Analyze the lifecycle of an individual call using the flame graph and the span hierarchy.
 
 • The attached Tempo trace is 2.08 seconds, with about 2 seconds in fault_injection_delay.
   INSERT and SELECT took 236.08 µs and 117.39 µs, respectively. The case isolates the injected application-level wait.
```

![PNG](../assets/png/alerting-phase3_00.png)
![PNG](../assets/png/alerting-phase3_01.png)

> Technical Review Note (09-02, 09-03): The request table and Tempo screenshot show different Trace IDs.
> The SHA of the version that ran was not recorded. Verifying the historical 2.01-second and 99.8% pairing requires the original spans from the same Trace ID.


</ul>
</details>

<br>

#### *★　Phase 4 : Remediation Action & Metric Convergence*
> *Remediate the fault and verify how quickly the metrics and heatmap converge,<br>then confirm that the alert pipeline automatically sends the Resolved notification.*

<details>
<summary><b><i>　4.1.　Post-Incident </i></b></summary>
<ul>

```
 • The operator calls the admin API to remove the fault injection.
   curl -X GET "http://127.0.0.1:8000/admin/remove-inject"
   
 • Observe changes in the heatmap distribution and receipt of the Resolved notification. 
   Verifying throughput recovery requires requests/s measurements from the same time window.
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
| *Detection* | *Single interval* | *Injection to notification dispatch* | *40 sec* |
| *Diagnosis* | *Single interval* | *Alert receipt to identification in Tempo* | *5 sec* |
| *Recovery* | *Single interval* | *Manual removal to metric recovery* | *40 sec* |
| *Total* | *Sum of intervals* | *Sum of the three reported durations* | *85 sec* |

<br><br><br>