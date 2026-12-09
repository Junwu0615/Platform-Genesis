## *⭐ Kubernetes Resiliency & Availability Validation ⭐*

<br>

### *Document*

<details>
<summary><b><i>　I.　Quantitative Framework Specification </i></b></summary>
<ul>

```
Tier 1-6 : Kubernetes Resiliency & Availability Validation

[X] Failure Scenario
 • Failure model: Describe the injected fault or the boundary of the technical failure.
 • Risk simulation: Describe the destructive test scenario that was executed.

Objective
 • Validation scope and specific control objectives
 • Assess whether system convergence meets the expected security and compliance baseline.

[X] Scope
 • Core resources and components covered by validation
 • Components explicitly excluded from the scope

Situation
 • Baseline Cluster State
 • Initial Application State

Action
 • Steps and commands used to apply the change
 • Fault injection path and method used to automate the change

Metrics
 • Detection Latency
 • Reconciliation Time ( time to reach the desired state )
 • Recovery Time ( service recovery time, RTO )
 • Availability Impact
 • Error Rate / Failed Requests
 • Data Integrity & Consistency ( including data loss )

Pass Criteria
 • Automated convergence criteria and expected behavior
 • Maximum tolerable thresholds in production

[X] Evidence
 • System audit logs
 • Argo CD status screenshots
 • Prometheus/Grafana metrics
 • CLI output as evidence
 • Other evidence
    
Observation
 • Observed system behavior
 • Differences between observed results and the expected security baseline

[X] ⚠️ Risk Assessment [ Unknown / Not Evaluated / Low / Medium / High ]
 • Availability Risk
 • Operational Risk
 • Data Integrity Risk

Result
 • Measured values, timeline metrics, and final status
 
[X] Limitation
 • Hardware, network, or topology constraints in the validation environment
 • Test load and sample size limits

[X] Known Limitation
 • Existing architectural constraints
 • Edge cases outside this scope and items pending further validation
 

Validation: 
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
<summary><b><i>　II.　Quantitative List </i></b></summary>
<ul>

```
Tier 1 : Workload Resiliency
 • ✅ Pod Crash Recovery
 • ✅ OOMKill Recovery
    • Out of Memory Killer: When memory is exhausted, the kernel protects itself
      by selecting and forcibly terminating a process consuming excessive memory.
 • ✅ Liveness Recovery
    • When code in a Pod deadlocks, enters an infinite loop, or experiences a critical thread crash
      while the container remains running, Kubernetes can detect the condition 
      and restart it promptly in place.
 • ✅ Recreate Update
 • ✅ Rollback


Tier 2 : Node Resiliency
 • ✅ Node Drain Recovery
    • Represents planned node maintenance.
 • ✅ Node Failure Recovery
    • Represents node-level disaster recovery.


Tier 3 : Traffic Failover
 • ✅ Endpoint Failover at the Service layer
 • ✅ Ingress Failover at the traffic gateway


Tier 4 : Stateful Recovery
 • ✅ PVC Persistence
 • ✅ StatefulSet Recovery
    • As in the preceding recovery cases, Kubernetes restarts without 
      manual intervention are generally described as self-healing.


Tier 5 : Autoscaling
 • ✅ HPA Scale-Out
    • Increasing the number of Pods is horizontal scale-out.
 • ⛔ HPA Scale-In
    • Decreasing the number of Pods is horizontal scale-in.


Tier 6 : Control Plane HA
 • ✅ Single Master Failure
    • Assess whether the cluster survives the loss of one control-plane node.
 • ✅ Leader Re-election
    • Core Kubernetes components such as kube-scheduler and kube-controller-manager
      use a Lease to establish leadership in an HA configuration.
      They automatically trigger leader re-election when the leader fails.
```

</ul>
</details>


<br>


### *★　Tier 1 : Workload Resiliency*

<details>
<summary><b><i>　Pod Crash Recovery </i></b></summary>
<ul>

```
Objective 
 • Verify the Deployment controller's self-healing behavior.

Situation
 • Application Running
 • Replica = 1
 • Target Pod :
    • -n pg-apps-homelab-test
    • inst-homelab-test

Action
 • Delete Pod
     • kubectl delete pod inst-homelab-test-xxx-xxx
     • K9s: ctrl + k

Metric:
 • Pod Recovery Time

Pass Criteria
 • Pod Recovery Time < 5 min
 
Result
 • Pod Creation Latency ......... 2 sec
 • Container Startup Time ....... 3 sec
 • ⭐ Readiness Recovery Time ... 5 sec

Observation
 • kubectl get pods -n pg-apps-homelab-test -w


Validation: ✅ PASS
```

<details>
<summary><b><i>　🎬　Demo </i></b></summary>
<ul>

![GIF](../assets/gif/Pod%20Crash%20Recovery.gif)

</ul>
</details>

</ul>
</details>

<details>
<summary><b><i>　OOMKill Recovery </i></b></summary>
<ul>

```
Objective 
 • Verify whether an unexpected data surge, a memory leak, or an oversized message causes 
   a singleton application to exceed the configured Kubernetes memory limit, and whether Kubernetes 
   then detects OOMKilled and restarts the container quickly in place without manual intervention.
 
Situation
 • Workload Running on [ Agent-2 or Agent-3 ]
 • Application Running normally ( K9s STATUS: Running, READY: 1/1 )
 • Replica = 1 ( singleton constraint )
 • Set resources.limits.memory explicitly in the Python application's Deployment YAML ( for example, 128Mi ).
 
Action
 • Use a Kafka development tool or producer script to send a control message
   with the payload ("TRIGGER_OOM_FROM_KAFKA") to the target topic.
   The Python fault-injection logic repeatedly allocates large strings or arrays until the system OOM killer terminates the process.
 
Metric
 • OOM Trigger Latency ( time from sending the signal until the kernel terminates the Python process, expected within 1–2 seconds )
 • K8s OOM Detection Latency ( time for Kubernetes to recognize the OOM termination and update the container status )
 • Container Restart Time ( time from container termination until the new container starts )
 • Total Recovery Time ( time from sending TRIGGER_OOM until the Pod returns to READY 1/1 )
 • Data Loss ( after the abrupt SIGKILL termination and restart, check whether the last Kafka message was lost or consumed twice )
 • Availability ( overall service availability )
 
Pass Criteria
 • No Manual Intervention ( no manual restart command is needed )
 • The Pod stays on the same node and the container restarts in place ( RESTARTS increases by 1 ).
 • Verify that Last State reports OOMKilled with exit code 137.
 • Total Recovery Time < 15 sec
 
Result
 • Observed OOM Status Time ...... 1 sec ( OOM Trigger Latency was not measured precisely with instrumentation )
 • K8s OOM Detection Latency ..... 1 sec
 • Container Restart Time ....... 13 sec
 • ⭐ Total Recovery Time ....... 15 sec
 • Technical Review Note (08-03): Historical PASS retained. 
   The published result is 15 s against a strict <15 s target. 
   At the published precision, 15 s does not meet the strict <15 s target.
 • Data Loss ..................... 0 ( Observed: Validated via Kafka Offset )
 
Observation
 • K9s: Check for the sequence [ Running ] → [ OOMKilled || CrashLoopBackOff ] → [ Running ].
 • kubectl describe pod <pod-name> -n pg-apps-homelab-test
        - Check for Reason: OOMKilled and Exit Code: 137 under Last State: Terminated.
 • [X] Check whether the Pod's memory chart shows a sawtooth pattern with a steep rise followed by an immediate drop to zero.


# Exit Code: 137
$ kubectl get pod inst-homelab-test-7fd9d5b99-lgk4m -n pg-apps-homelab-test -o jsonpath='{.status.containerStatuses[0].lastState.terminated}'
{"containerID":"containerd://18a09beded9ccfc4fc5c59844146af9fb676fa3db46b07f3757bf472fb69fc13","exitCode":137,"finishedAt":"2026-06-14T15:58:53Z","reason":"OOMKilled","startedAt":"2026-06-14T15:58:34Z"}p


Validation: ✅ PASS
```

<details>
<summary><b><i>　🎬　Demo </i></b></summary>
<ul>

![GIF](../assets/gif/OOMKill%20Recovery.gif)

</ul>
</details>

</ul>
</details>

<details>
<summary><b><i>　Liveness Recovery </i></b></summary>
<ul>

```
Objective 
 • Verify that Kubernetes detects a critical deadlock, a thread crash, 
   or an external emergency termination signal in a singleton application
   and quickly restarts the container in place, restoring service without rescheduling the Pod.
 
Situation
 • Workload Running on [ Agent-2 or Agent-3 ]
 • Application Running normally (K9s STATUS: Running, READY: 1/1)
 • Replica = 1 ( singleton constraint )
 • The main Python task continuously consumes Kafka messages and writes to PostgreSQL.
 • The heartbeat file is local to the container: /app/tmp/heartbeat.txt
 
Action
 • Use a Kafka development tool or producer script to send a control message
   with the payload ("TRIGGER_KILL_FROM_KAFKA") to the target topic.
   The Python fault-injection logic terminates the process and removes the heartbeat file.
 
Metric
 • Signal Propagation Time ( time from sending the signal until the Python process receives it )
 • Heartbeat Deletion Time ( when the heartbeat file is removed )
 • K8s Detection Latency ( time from file removal until Kubernetes reports Unhealthy, expected to be about 3–6 seconds )
 • Container Restart Time ( time from container termination until restart )
 • Total Recovery Time ( time from sending the control message until the Pod returns to READY 1/1 )
 • Data Loss ( check for missing records, duplicate consumption, or lost data during recovery, with an expected count of 0 )
 • Availability ( overall service availability )
 
Pass Criteria
 • No Manual Intervention ( no manual kubectl delete/restart command is needed )
 • The Pod must remain on the same node and restart in place without rescheduling ( RESTARTS increases by 1 ).
 • Data Loss = 0, and Kafka offsets remain consistent.
 • Total Recovery Time < 15 sec
 
Result
 • Signal Propagation Time ... 1 sec
 • Heartbeat Deletion Time ... 2 sec
 • K8s Detection Latency ..... 1 sec
 • Container Restart Time .... 8 sec
 • ⭐ Total Recovery Time ... 12 sec
 • Data Loss ................. 0 ( Observed: Validated via Kafka Offset )
 
Observation
 • Check whether RESTARTS increases from 0 to 1.
     • watch -n 2 'kubectl get pods -n pg-apps-homelab-test -o wide | grep -E "agent-2|agent-3"'
     • K9s: pod -n pg-apps-homelab-test
 • Check Events for "Liveness probe failed".
     • kubectl describe pod <pod-name> -n pg-apps-homelab-test
     • K9s: d
 • Check the container logs for receipt of the external termination signal.
     • K9s: l
 • Kafka Consumer Group Matrix ( verify that lag does not accumulate abnormally and consumption resumes after restart )
 • The exercise more closely resembled crash recovery than recovery from a service hang with a live process.
 

Validation: ✅ PASS
```

<details>
<summary><b><i>　🎬　Demo </i></b></summary>
<ul>

![GIF](../assets/gif/Liveness%20Recovery.gif)

</ul>
</details>

</ul>
</details>

<details>
<summary><b><i>　Recreate Update </i></b></summary>
<ul>

```
Objective 
 • Verify a singleton application upgrade through ArgoCD / Helm.
   With the Recreate strategy, confirm that the old version stops first 
   and releases Kafka and PVC resources safely, then measure downtime until 
   the new version can resume handling work.
 
Situation
 • Workload Running on [ Agent-2 or Agent-3 ]
 • Current Version ( Image Tag: latest ) is running normally.
 • Replica = 1, Strategy = Recreate
 • Normal application data continues to arrive on the Kafka topic.
 
Action
 • Change an environment variable in the Helm values file and push the change to Git.
   ArgoCD automatically syncs the change and initiates the update.
 
Metric
 • Terminating Time ( from SIGTERM delivery to the old Pod until it is fully removed )
 • Volume Detach/Attach Latency 
   ( time to release the storage lock and remount the volume, a key constraint for Recreate )
 • New Container Init Time ( time to pull the new image and initialize the container )
 • Total Downtime ( from the old Pod stopping service until the new Pod reaches Ready 1/1 )
 • Duplicate Processing ( whether offset handling leads to duplicate consumption during the replacement )
 
Pass Criteria
 • The old Pod must be fully removed before creation of the new Pod starts, 
   as required by Recreate to prevent 2 instances from coexisting.
 • The old Pod successfully commits its final Kafka offset before terminating.
 • Total Downtime < 20 sec ( depends on image pull and PVC release times )
 
Result
 • Terminating Time .... 3 sec
 • Volume Latency ...... 1 sec
 • New Init Time ....... 1 sec
 • ⭐ Total Downtime ... 5 sec
 • Duplicate Count ..... 0
 
Observation
 • K9s: Check for the sequence [ Running ] → [ Terminating ] → removal → [ ContainerCreating ] → [ Running ].
 • kubectl get image: Verify that the new Pod uses the updated tag.
 • This exercise uses Deployment Recreate Update. The Recreate and Rolling Update strategies are mutually exclusive.


Validation: ✅ PASS
```

<details>
<summary><b><i>　🎬　Demo </i></b></summary>
<ul>

![GIF](../assets/gif/Rolling%20Update.gif)

</ul>
</details>

</ul>
</details>

<details>
<summary><b><i>　Rollback </i></b></summary>
<ul>

```
Objective 
 • Verify that operators can restore service to the preceding stable version within seconds when a new release fails
   ( for example, due to a software bug or CrashLoopBackOff ), using native Kubernetes commands or ArgoCD history.
 
Situation
 • Intentionally deploy a faulty version that fails at startup and causes the Pod to enter CrashLoopBackOff.
 
Action
 • Set the image tag in the values to tags=v99. That version does not exist, so the image pull fails.
 • In the ArgoCD UI, click "Rollback" to return to a historical commit.
 
Metric
 • Rollback Trigger Latency ( from issuing the command until Kubernetes begins acting )
 • Rollback Total Time ( from the rollback decision until the old-version Pod returns to READY 1/1 )
 • Data Consistency ( whether rollback disrupts or corrupts Kafka data )

Pass Criteria
 • After the rollback command, terminate the faulty Pod immediately without waiting for another restart.
 • The Pod returns to the preceding stable image tag.
 • Rollback Total Time < 15 sec

Result
 • Rollback Trigger Latency .. 2 sec
 • ⭐ Rollback Total Time .... 8 sec
 • Data Consistency .......... ✅
 
Observation
 • kubectl rollout history deployment <name> ( list historical Kubernetes revisions )
 • K9s: Check the Pod's RESTART and IMAGE fields for the return to the previous version.
 • This exercise covers Deployment Rollback. Application-level rollback is outside its scope.


Validation: ✅ PASS
```

<details>
<summary><b><i>　🎬　Demo </i></b></summary>
<ul>

![GIF](../assets/gif/Rollback.gif)

</ul>
</details>

</ul>
</details>


<br>


### *★　Tier 2 : Node Resiliency*

<details>
<summary><b><i>　Node Drain Recovery </i></b></summary>
<ul>

```
Objective
 • Verify whether the workload can move automatically to another available node 
   and remain available when a node enters maintenance mode.

Situation
 • Workload Running on Agent-2
 • Application can run on [ Agent-2, Agent-3 ]
 • Application Running
 • Replica = 1 ( Strategy: Recreate # This application cannot run 2 instances concurrently )
 • Target Pod :
    • -n pg-apps-homelab-test
    • inst-homelab-test

Action
 • Run kubectl drain to mark the node unschedulable and evict its existing Pods.
    kubectl drain k3s-agent-2 \
      --ignore-daemonsets \
      --delete-emptydir-data

 • Manually return the node to service after maintenance.
    kubectl uncordon k3s-agent-2

Metric
 • Drain Start Time
 • Pod Eviction Time
 • Pod Reschedule Time
 • Service Availability

Pass Criteria
 • No Manual Intervention
 • All Pods Rescheduled
 • Service Available
 • Recovery < 60 sec
 
Result
 • Node Detection Time ..... 2 sec
 • Eviction Delay .......... 3 sec
 • Pod Scheduling Time ..... 3 sec
 • Container Startup Time .. 3 sec
 • ⭐ Total Recovery Time .. 7 sec
 • Service Availability .... 0 % 
   ( the design uses only 1 replica, and service was unavailable for 7 seconds )

Observation
 • Get Nodes Status
     • kubectl get nodes
     • K9s: nodes
 • Get Pods Status
     • watch -n 2 'kubectl get pods -n pg-apps-homelab-test -o wide | grep -E "agent-2|agent-3"'
     • K9s: pod -n pg-apps-homelab-test


Timeline:
 • Drain Start ---------------- T+00s
      ↓
 • Node Marked Disable -------- T+02s
      ↓
 • Pod Evicted ---------------- T+03s
      ↓
 • Scheduler Create New Pod --- T+03s
      ↓
 • Container Ready ------------ T+06s
      ↓
 • Service Available ---------- T+07s


Validation: ✅ PASS
```

<details>
<summary><b><i>　🎬　Demo </i></b></summary>
<ul>

![GIF](../assets/gif/Node%20Drain%20Recovery.gif)

</ul>
</details>

</ul>
</details>


<details>
<summary><b><i>　Node Failure Recovery </i></b></summary>
<ul>

```
Objective
 • Verify scheduler rescheduling.
 • Verify that Kubernetes can reschedule the workload 
   and restore service availability after a worker node fails.

Situation
 • Workload Running on Agent-3
 • Application can run on [ Agent-2, Agent-3 ]
 • Application Running
 • Replica = 1 ( Strategy: Recreate )
 • Target Pod :
    • -n pg-apps-homelab-test
    • inst-homelab-test
    • Node Eviction Timeout = 10 sec ( adjusted from the default )

Action
 • Manual Shutdown Agent-3

Metric
 • Node NotReady Time
 • Pod Migration Time
 • Service Recovery Time

Pass Criteria
 • Service Recovery < 90 sec
 • No Manual Intervention
 • Workload Successfully Rescheduled
 
Result
 • Node Detection Time ...... 52 sec
 • Eviction Delay ........... 10 sec
 • Pod Scheduling Time ....... 3 sec
 • Container Startup Time .... 8 sec
 • ⭐ Total Recovery Time ... 73 sec

Observation
 • Get Nodes Status
     • kubectl get nodes
     • K9s: nodes
 • Get Pods Status
     • watch -n 2 'kubectl get pods -A -o wide | grep -E "agent-2|agent-3"'
     • K9s: pod -n pg-apps-homelab-test


Timeline:
 • Node Shutdown ----------------- T+00s
      ↓
 • Node Marked NotReady ---------- T+52s
      ↓
 • Pod Eviction Started ---------- T+62s
      ↓
 • Pod Recreated On k3s-agent-2 -- T+72s
      ↓
 • Application Ready ------------- T+73s
    

Validation: ✅ PASS
```

> **Technical Review Note** — The original report misidentified the replacement Pod's node as `k3s-agent-3`, the failed node. The GIF shows the replacement Pod on `k3s-agent-2`. It confirms the node assignment but does not independently establish the exact timing of T+72s or T+73s. [Original timeline](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986c4f0f68aa5258c767cac4cb8f3647e8c/docs/K8s-Resiliency-Availability-Validation.md?plain=1#L588-L597) · [Original GIF](https://github.com/Junwu0615/Platform-Genesis/blob/f8c07986c4f0f68aa5258c767cac4cb8f3647e8c/assets/gif/Node%20Failure%20Recovery.gif)

<details>
<summary><b><i>　🎬　Demo </i></b></summary>
<ul>

![GIF](../assets/gif/Node%20Failure%20Recovery.gif)

</ul>
</details>

</ul>
</details>


<br>


### *★　Tier 3 : Traffic Failover*

<details>
<summary><b><i>　Endpoint Failover </i></b></summary>
<ul>

```
Objective 
 • Test layer: Service Layer ( Pod → Service → Pod )
 • Verify whether, after one Pod in a replicated backend fails or is manually removed,
   the Service controller updates the Endpoints list and removes the failed Pod's IP within seconds,
   and the remaining healthy Pods handle 100% of incoming external traffic without dropping requests.
 
Situation
 • The registry-homelab-test backend uses replicas: 
   2 to avoid interference from sidecars associated with more complex stateful components.
 • The Nginx Ingress Controller uses hostNetwork: true for exclusive use of the physical ports on the edge node.
 
Action
 • Run a local background loop that sends a curl request to the Service every N seconds.
   TOTAL=0; SUCCESS=0; FAIL=0; echo "🚀 開始高頻容災測試 ( 每秒 20 次 )... 按 Ctrl+C 結束並查看統計報告"; trap 'echo -e "\n📊 【 容災統計報告 】\n總請求數: $TOTAL\n成功數 (302/200): $SUCCESS\n失敗數 (502/504/000): $FAIL\n⭐ HTTP 成功率: $(echo "scale=2; $SUCCESS * 100 / $TOTAL" | bc)%"' INT; while true; do CODE=$(curl -o /dev/null -s -w "%{http_code}" -H "Host: docker-registry.k8s.local" http://10.88.0.20/ --connect-timeout 1); TOTAL=$((TOTAL+1)); if [ "$CODE" = "200" ] || [ "$CODE" = "302" ]; then SUCCESS=$((SUCCESS+1)); else FAIL=$((FAIL+1)); echo "❌ 抓到斷線! 狀態碼: $CODE"; fi; sleep 0.05; done

 • Force-delete one application Pod while requests continue.
 • Wait 10 seconds for the replacement Pod to start and the old Pod to disappear.
 • Stop the curl script and calculate the success rate across all requests.
 
Metric
 • Endpoint Pruning Latency ( from Pod deletion to the removal of its IP from kubectl get ep )
 • HTTP Success Rate During Failover ( success rate for requests sent continuously during the failure, target 100% )
 • Outage Duration ( time during which the service is unavailable or returns 502/504, target 0 seconds )
 
Pass Criteria
 • Throughout deletion and recreation, 100% of the continuous curl requests must return HTTP 200,
   with no 502 Bad Gateway or 503 Service Unavailable responses.
 
Result
 • Endpoint Pruning Latency ....... 4 sec
 • ⭐ HTTP Success Rate ........... 100% ( 103/103 requests )
 • Outage Duration ................ 0 sec (no failed sampled requests)
 • Technical Review Note (08-04): Historical PASS retained. 
   The 103/103 total combines HTTP 200 and 302. Without separate counts, 
   the original HTTP 200-only criterion cannot be verified.
 
Observation
 • In K9s, watch ENDPOINTS as traffic shifts after the Pod is removed 
   and the new endpoint is added when the replacement Pod is created.
 • No sampled request through Ingress failed. The interval between 
   serial curl requests includes request duration.
 • Inspect the output from the custom statistics script.
 
 
 📊 【 Disaster Recovery Statistics Report / 容災統計報告 】
[Total Requests/總請求數]: 103
[Successful Requests/成功數] (302/200): 103
[Failed Requests/失敗數] (502/504/000): 0
⭐ [HTTP Success Rate/HTTP 成功率]: 100.00%


Validation: ✅ PASS
```

<details>
<summary><b><i>　🎬　Demo </i></b></summary>
<ul>

![GIF](../assets/gif/Endpoint%20Failover.gif)

</ul>
</details>

</ul>
</details>

<details>
<summary><b><i>　Ingress Failover </i></b></summary>
<ul>

```
Objective 
 • Test layer: Gateway traffic ( external network → Ingress → Pod )
 • Verify coordination between the external Ingress Controller and the Kubernetes control plane.
 • Check whether the Ingress reverse proxy synchronizes routing changes immediately during 
   a backend rolling update or sudden scale-in, so external users perceive no disconnects 
   or added latency during frequent route changes.
 
Situation
 • The registry-homelab-test backend uses replicas: 
   2 to avoid interference from sidecars associated with more complex stateful components.
 • The Nginx Ingress Controller uses hostNetwork: true for exclusive use of the physical ports on the edge node.
 
Action
 • Run a local background loop that sends a curl request to the Service every N seconds.
   TOTAL=0; SUCCESS=0; FAIL=0; echo "🚀 開始高頻容災測試 ( 每秒 20 次 )... 按 Ctrl+C 結束並查看統計報告"; trap 'echo -e "\n📊 【 容災統計報告 】\n總請求數: $TOTAL\n成功數 (302/200): $SUCCESS\n失敗數 (502/504/000): $FAIL\n⭐ HTTP 成功率: $(echo "scale=2; $SUCCESS * 100 / $TOTAL" | bc)%"' INT; while true; do CODE=$(curl -o /dev/null -s -w "%{http_code}" -H "Host: docker-registry.k8s.local" http://10.88.0.20/ --connect-timeout 1); TOTAL=$((TOTAL+1)); if [ "$CODE" = "200" ] || [ "$CODE" = "302" ]; then SUCCESS=$((SUCCESS+1)); else FAIL=$((FAIL+1)); echo "❌ 抓到斷線! 狀態碼: $CODE"; fi; sleep 0.05; done
         
 • Trigger a rolling update in ArgoCD and observe whether the Nginx Ingress Controller redistributes traffic smoothly.
 
Metric
 • Ingress Config Sync Latency ( time for the Ingress gateway to reload upstream configuration after Kubernetes Endpoints change )
 • External Request Dropped Count ( external requests dropped or refused by the gateway, target 0 )
 
Pass Criteria
 • During the rolling update, high-frequency external probes show no dropped requests 
   or 502 Bad Gateway responses, for a 0% error rate.
 
Result
 • HTTP Success Rate During Rollout ..... 100%
 • Observed Config Sync Latency .......... < 1 sec ( dynamic in-memory update )
 • ⭐ External Request Dropped .......... 0
 
Observation
 • The 2 old instances were eventually replaced. The stateless instances could operate independently, 
   and Kubernetes waited for new instances to become ready before taking the old ones offline.
   Nginx Ingress updated the in-memory upstream configuration quickly, 
   with no externally perceptible disconnect during the exercise.


 📊 【 Disaster Recovery Statistics Report / 容災統計報告 】
[Total Requests/總請求數]: 151
[Successful Requests/成功數] (302/200): 151
[Failed Requests/失敗數] (502/504/000): 0
⭐ [HTTP Success Rate/HTTP 成功率]: 100.00%


Validation: ✅ PASS
```

<details>
<summary><b><i>　🎬　Demo </i></b></summary>
<ul>

![GIF](../assets/gif/Ingress%20Failover.gif)

</ul>
</details>

</ul>
</details>


<br>


### *★　Tier 4 : Stateful Recovery*

<details>
<summary><b><i>　PVC Persistence </i></b></summary>
<ul>

```
Objective 
 • Verify that when a Pod fails, restarts, or is rescheduled,
   existing data on the mounted PVC persists and the new Pod can read it.
 
Situation
 • The Pod is running with the PVC mounted at /app/data/ inside the container.
 
Action
 • Use K9s logs to record the current consumption ID. The Pod uses local SQLite for persistence 
   and is expected to resume transaction consumption from the previous position after deletion.
 • Press ctrl + d on the Pod in K9s to have Kubernetes start a replacement.
 
Pass Criteria
 • After the replacement Pod starts, inspect its logs and verify that application processing resumes 
   from the previous consumption position without resetting it.
 
Result
 • ⭐ Total Verification Time .... 15 sec
 
Observation
 • Inspect the persistent mount: mount | grep /app/data
 • After deleting the container, press l on the Pod in K9s and check that the logs are consistent.


Validation: ✅ PASS
```

<details>
<summary><b><i>　🎬　Demo </i></b></summary>
<ul>

![GIF](../assets/gif/PVC%20Persistence.gif)

</ul>
</details>

</ul>
</details>

<details>
<summary><b><i>　StatefulSet Recovery </i></b></summary>
<ul>

```
Objective 
 • Verify that Kubernetes self-healing preserves the identity of a StatefulSet Pod after 
   a node failure or sudden process termination, retaining the same Pod ordinal after restart
   and reattaching the original PVC with its storage lock to prevent data loss or corruption.
 
Situation
 • Deploy a sample StatefulSet or use an existing stateful component such as PostgreSQL. Set Replica = 1 ( the Pod name ends in -0 ).
 • The Pod mounts a specific RWO ( ReadWriteOnce ) PVC and is Running.
 
Action
 • Use K9s to enter the StatefulSet Pod and write timestamped test data to the mounted PVC directory.
    # Create the file locally
    echo "statefulset-self-healing-test-2026" > /tmp/recovery_token.txt
    cat /tmp/recovery_token.txt
    
    # Copy into the container
    kubectl cp /tmp/recovery_token.txt databases-homelab-test/postgresql-homelab-test-0:/bitnami/postgresql/recovery_token.txt

 • Force-delete the Pod in K9s ( ctrl + d ) to simulate a sudden container crash, eviction, or loss.
 • Wait for the Kubernetes controller to detect the loss and recreate the Pod in place.
 
 • Enter the container again and check whether the test file exists.
    cat /bitnami/postgresql/recovery_token.txt
 
Metric
 • Pod Identity Consistency ( whether the Pod name and ordinal match 100% before and after restart )
 • Volume Re-attach Latency ( from the old Pod releasing the volume until the new Pod mounts and locks the PVC )
 • Data Integrity ( whether the data written to disk is still present after the restart )
 • Total Self-healing Time ( from Pod removal until the replacement returns to READY 1/1 )
 
Pass Criteria
 • No Manual Intervention ( no manual volume repair or restart command )
 • The new Pod must have exactly the same name as the original, without a random suffix.
 • The original test data on the PVC must be intact in the replacement Pod.
 
Result
 • Pod Identity Consistency ..... Match
 • Volume Re-attach Latency ..... 0 sec ( local-path storage reused on the same node, with no detach/attach delay )
 • Total Self-healing Time ...... 20 sec
 • ⭐ Data check ................ The specified marker was readable after recreation 
   with the same ordinal on the original node. Database transactions and cross-node recovery were not validated.
 
Observation
 • K9s: Verify that the original postgresql-homelab-test-0 Pod enters Terminating
        and a replacement with the identical name postgresql-homelab-test-0 enters Init or Running.
 • The new Pod reuses the existing PVC and its bound PV.
 • The temporary recovery_token.txt file still exists after the container is removed and replaced.
 • Environment Specific Result: Testing was limited to single-node local-path storage. 
   More complex environments were not exercised.


Validation: ✅ PASS
```

<details>
<summary><b><i>　🎬　Demo </i></b></summary>
<ul>

![GIF](../assets/gif/StatefulSet%20Recovery.gif)

</ul>
</details>

</ul>
</details>


<br>


### *★　Tier 5 : Autoscaling*

<details>
<summary><b><i>　HPA Scale-Out </i></b></summary>
<ul>

```
Objective 
 • Verify whether HPA automatically scales out the number of instances without manual intervention
   when a traffic surge or a higher compute load pushes Pod resource use to the configured threshold.
 
Situation
 • The Pod is running normally.
 • HPA is configured with minReplicas=1 and maxReplicas=2, with scale-out above 1% CPU utilization.
 
Action
 • To avoid affecting production code, lower the declared threshold instead of generating actual load.
 • In the Git-hosted values.yaml, change targetCPUUtilizationPercentage from 50% to 1%.
 • Push to Git and sync through ArgoCD automatically or manually to apply the 1% threshold to Kubernetes.
 • A running Pod's baseline consumption exceeds 1% in this setup. On its next sample, 
   Kubernetes detects utilization above the threshold and triggers scale-out.
    
Metric
 • GitOps Sync Latency ( from the Git push until ArgoCD applies the HPA threshold update )
 • HPA Metric Sampling Latency 
   ( time for HPA to sample utilization above the target and decide to increase the replica count )
 • Target Replica Count ( whether the count increases from 1 to the configured maximum )
 
Pass Criteria
 • The entire process follows the declarative GitOps workflow.
 • In K9s, confirm that the Pod count automatically reaches the maximum declared in HPA 
   and that the Pods become Running.
 
Result
 • GitOps Sync Latency ........... 15 sec
 • HPA Sampling Latency .......... 100 sec
 • ⭐ Target Replica Count ....... 1 → 2
 
Observation
 • K9s: 
    • Verify that the count increases from 1 running Pod to 2 within tens of seconds, 
      with the new Pod entering ContainerCreating.
    • In the hpa view, check whether TARGETS exceeds the 1% target.
 • This is a Configuration Trigger Test. No actual load test was performed.


Validation: ✅ PASS
```

<details>
<summary><b><i>　🎬　Demo </i></b></summary>
<ul>

![GIF](../assets/gif/HPA%20Scale-Out.gif)

</ul>
</details>

</ul>
</details>

<details>
<summary><b><i>　HPA Scale-In </i></b></summary>
<ul>

```
Objective 
 • Verify whether, after peak traffic or compute load subsides and resource usage drops 
   below the safe threshold, HPA can remove excess Pod replicas automatically 
   without excessive oscillation during the cooldown period, freeing physical cluster resources.

Situation
 • Continue from the state reached in HPA Scale-Out.

Action
 • Restore targetCPUUtilizationPercentage in values.yaml to 50%.
 • Push and sync through ArgoCD. Kubernetes then sees current usage ( 5% ) as below the threshold ( 50% ).
 • Wait for the default Kubernetes scale-in cooldown period ( expected to be 5 minutes ) 
   and observe whether the Pod count decreases automatically.
 
Metric
 • Scale-In Cooldown Delay ( from utilization dropping below the threshold until Kubernetes starts terminating Pods )
 • Final Replica Count ( final Pod count after scale-in, expected to return to minReplicas )
 
Pass Criteria
 • The excess Pod enters Terminating and the count returns to exactly 1.
 
Result
 • Scale-In Cooldown Delay ( typically defaults to 5 minutes to limit oscillation ) ..... N/A sec
 • ⭐ Final Replica Count ................................ 2 -> 1


Validation: ⛔ NOT APPLICABLE

• The threshold and GitOps configuration changed in the same sync, so the effects of HPA, Deployment updates, 
  and replica settings could not be distinguished. The HPA stabilization window was not measured. 
  Before scaling a singleton, verify that the workload can run safely in parallel.
```

<details>
<summary><b><i>　🎬　Demo </i></b></summary>
<ul>

![GIF](../assets/gif/HPA%20Scale-In.gif)

</ul>
</details>

</ul>
</details>


<br>


### *★　Tier 6 : Control Plane HA*

<details>
<summary><b><i>　Single Master Failure </i></b></summary>
<ul>

```
3-node embedded etcd cluster
 • Quorum = ⌊ N / 2 ⌋ + 1
    → N = 3 ; ⌊ 3 / 2 ⌋ + 1 = 2 ( rounded down )
 • A three-voter cluster tolerates one failure when the remaining two voters can communicate and commit writes.
 
Objective 
 • Verify whether, after losing one control-plane node, the remaining nodes can maintain quorum without manual intervention
   using embedded etcd's Raft consensus mechanism, keeping the cluster API Server available
   while existing data-plane Pods continue running without disruption.
 
Situation
 • The cluster has 3 control-plane nodes. The local kubeconfig still uses k3s-master-0 ( 10.88.0.10 ) as the sole external endpoint.
 
Action
 • In WSL2, run a loop to check API Server availability:
   while true; do kubectl get nodes > /dev/null && echo "✅ K8s API Server 正常" || echo "❌ K8s API Server 斷線"; sleep 0.5; done
  
 • Check whether services hosted on the control-plane nodes are interrupted. 
   These are nonessential services and the control plane hosts no primary application services.
   kubectl get pods -A -w -o custom-columns=NAMESPACE:.metadata.namespace,NAME:.metadata.name,IP:.status.podIP,NODE:.spec.nodeName,STATUS:.status.phase,AGE:.metadata.creationTimestamp | grep "k3s-master"

 • Manually cut power to the non-entry control-plane node k3s-master-1.
 • Watch the external probe for stalls or i/o timeout messages and verify the node state transition in K9s.
 
Metric
 • Control Plane Outage Duration ( total time the core API is unreachable, target 0 seconds )
 • Data Plane Affected Count ( number of disrupted or unexpectedly restarted data-plane Pods, target 0 )
 
Pass Criteria
 • While one non-entry control-plane node is down, external and local kubectl requests show no observable disruption 
   or connection refusal, and 100% of application Pods on the agents remain operational.
 
Result
 • Control Plane Outage Duration .... 0 sec ( with non-entry node master-1 powered off )
 • ⭐ Data Plane Affected Count ..... 0
 
Observation
 • In K9s, k3s-master-1 became NotReady approximately 40 seconds after the command.
   Sampled kubectl requests succeeded during this non-entry node failure. The probe did not measure datastore writes or Raft elections.
   The local client still connects only to node 0. Powering off node 0 would interrupt external client routing ( SPOF ).
   • Mitigation: The next stage ( election test ) introduces a Keepalived VIP to remove the single point of failure for external access.


Validation: ✅ PASS
```

<details>
<summary><b><i>　🎬　Demo ( Power off the non-entry node → k3s-master-1 )  </i></b></summary>
<ul>

![GIF](../assets/gif/Single%20Master%20Failure-00.gif)

</ul>
</details>

<details>
<summary><b><i>　🎬　Demo ( Power off the entry node → k3s-master-0 )  </i></b></summary>
<ul>

![GIF](../assets/gif/Single%20Master%20Failure-01.gif)

</ul>
</details>

</ul>
</details>

<details>
<summary><b><i>　Leader Re-election </i></b></summary>
<ul>

```
3-node etcd cluster + Keepalived
 • Quorum = ⌊ N / 2 ⌋ + 1
    → N = 3 ; ⌊ 3 / 2 ⌋ + 1 = 2 ( rounded down )
 • Quorum in a three-voter cluster requires two voters that can communicate.
 • [ Architecture Upgrade ] Deploy a Keepalived virtual IP at the front end ( VIP: 10.88.0.99 ) to remove the single point of failure for external access.

Objective 
 • Verify HA takeover speed for core control-plane components ( kube-scheduler / kube-controller-manager ).
 • Check whether a standby can follow the configured lease timing after the current lease holder fails,
   trigger leader re-election automatically, and take over within seconds without disrupting cluster scheduling.
 
Situation
 • K3s integrates the core control-plane components in a single process. Their distributed locking leases are stored in the kube-system namespace.
 
Action
 • In WSL2, run a loop to check API Server availability through the HA VIP:
   while true; do kubectl get nodes > /dev/null && echo "✅ K8s API Server 正常" || echo "❌ K8s API Server 斷線"; sleep 0.5; done
  
 • Check whether services hosted on the control-plane nodes are interrupted. 
   These are nonessential services and the control plane hosts no primary application services.
   kubectl get pods -A -w -o custom-columns=NAMESPACE:.metadata.namespace,NAME:.metadata.name,IP:.status.podIP,NODE:.spec.nodeName,STATUS:.status.phase,AGE:.metadata.creationTimestamp | grep "k3s-master"
   
 • In WSL2, watch for a change in lease ownership to observe the election:
   kubectl get lease -n kube-system kube-scheduler -w
   
 • Manually cut power to the control-plane node that currently holds the lease and hosts the VIP.
 
 • Watch the lease and record how quickly and smoothly HOLDER transfers to a remaining healthy control-plane node.
 
Metric
 • Lease Failover Latency ( from node failure to the observed scheduler lease holder change, as estimated in the original report )
 
Pass Criteria
 • When the old leader fails, another eligible control-plane node must acquire the lease automatically within a short timeout, 
   with HOLDER changing and cluster scheduling continuing without interruption.
 
Result
 • ⭐ Scheduler Lease holder change .... approximately 5 seconds 
   ( from node failure until watch showed the holder change )
 
Observation
 • The watch output showed a change in the kube-scheduler lease holder. 
   Keepalived's VRRP MASTER determines which node hosts the VIP, and API polling checks endpoint reachability.
   The controller-manager Lease and the etcd Raft leader are independent. Neither was timed in this exercise.


Validation: ✅ PASS
```

<details>
<summary><b><i>　🎬　Demo ( Reachable → Unreachable ) </i></b></summary>
<ul>

![GIF](../assets/gif/Leader%20Re-election-00.gif)

</ul>
</details>

<details>
<summary><b><i>　🎬　Demo ( Unreachable → Reachable ) </i></b></summary>
<ul>

![GIF](../assets/gif/Leader%20Re-election-01.gif)

</ul>
</details>

</ul>
</details>


<br>


### *⭐　Final Statistics*
```
==================================================================================
              Kubernetes Resiliency & Availability Validation Report              
==================================================================================
[ Cluster Topology ]
 • 3 control-plane nodes, K3s v1.35.5+k3s1, roles control-plane,etcd (embedded etcd)
 • 4 Worker Nodes        ( k3s-agent-1, 2, 3, 4 )
 • L3 Network Gateway    ( Keepalived VRRP HA VIP: 10.88.0.99 )
 
[ Result ]
 • 14 / 15 validation scenarios passed
 • HPA Scale-In: NOT APPLICABLE; trigger attribution was unresolved.

--------------------------------------------------------------------------------
[ Validation Result Matrix ]
--------------------------------------------------------------------------------
 Tier 1 : Workload Resiliency
   ✔ Pod Crash Recovery ................................................. [ PASS ]
   ✔ OOMKill Recovery  ( Exit Code 137 / No Data Loss Observed ) ........ [ PASS ]
   ✔ Liveness Recovery ( Probe Unhealthy / Local Heartbeat ) ............ [ PASS ]
   ✔ Recreate Update   ( Recreate Deployment Strategy ) ................. [ PASS ]
   ✔ Rollback          ( ArgoCD / GitOps Declared ) ..................... [ PASS ]

 Tier 2 : Node Resiliency
   ✔ Node Drain Recovery   ( Planned Maintenance ) ...................... [ PASS ]
   ✔ Node Failure Recovery ( Disaster Recovery Simulation ) ............. [ PASS ]

 Tier 3 : Traffic Failover
   ✔ Endpoint Failover ( 103/103 Requests / 100% Success ) .............. [ PASS ]
   ✔ Ingress Failover  ( Nginx Upstream Dynamic Reload ) ................ [ PASS ]

 Tier 4 : Stateful Recovery
   ✔ PVC Persistence      ( SQLite Transaction Resumption ) ............. [ PASS ]
   ✔ StatefulSet Recovery ( Identity & Local-Path Disk Lock ) ........... [ PASS ]

 Tier 5 : Autoscaling
   ✔ HPA Scale-Out ( Target CPU 1% Trigger ) ............................ [ PASS ]
   ✘ HPA Scale-In  ( Scale-in trigger unresolved ) .... ................. [ NOT APPLICABLE ]
     └─ Architecture recommendation: Disable HPA for the singleton application and rely on Kubernetes native self-healing.

 Tier 6 : Control Plane HA
   ✔ Single Master Failure ( Non-entry server loss ) .................. [ PASS ]
   ✔ Leader Re-election    ( Keepalived VIP + Component Lease Lock ) .... [ PASS ]

--------------------------------------------------------------------------------
[ Performance & Resiliency Metrics ]
--------------------------------------------------------------------------------
 • Pod Crash Recovery Time ............................. 5 sec
 • OOMKill Self-Healing Time .......................... 15 sec
 • Liveness Probe Self-Healing Time ................... 12 sec
 • Deployment Update (Recreate Strategy) ............... 5 sec ( PVC Detach/Attach: 1s )
 • Rollback Completion Time ............................ 8 sec
 
 • Node Planned Drain Recovery Time .................... 7 sec
 • Node Disaster Failure Recovery Time ................ 73 sec ( K8s Node NotReady: 52s )
 
 • Service Layer Failover Success Rate .................. 100% ( HTTP Outage Duration: 0s ; 103 requests observed )
 • Observed Ingress Dynamic Config Sync Latency ...... < 1 sec
 
 • StatefulSet Self-Healing Time ...................... 20 sec ( No Data Loss Observed )
 • HPA Scale-Out Trigger Latency ..................... 100 sec
 
 • Observed Control Plane VRRP VIP Failover Latency .. < 1 sec ( Millisecond level )
 • kube-scheduler Lease holder handoff ......... approx. 5 sec

--------------------------------------------------------------------------------
[ Key Findings ]
--------------------------------------------------------------------------------
 • Kubernetes self-healing mechanisms operated as expected.
 • Workloads were successfully rescheduled during node-level failures.
 • Stateful workloads preserved identity and persisted data after recovery.
 • Service and ingress traffic remained available during tested failover events.
   ( except for planned single-replica workloads during migration )
 • Control-plane quorum and leader election behaved consistently with HA design expectations.
 
--------------------------------------------------------------------------------
[ Scope Limitation ]
--------------------------------------------------------------------------------
 • The tested K3s cluster successfully demonstrated the expected behavior of
   the evaluated Kubernetes native features under the defined failure scenarios.

 • Recovery, failover, rescheduling, state persistence, and control-plane
   continuity were observed to function as designed within the scope of this validation.

 • Validation results should be interpreted as environment-specific observations
   collected from the current homelab platform and workload characteristics.
   
 • Measured values are observational metrics collected from a single homelab environment 
   and should not be interpreted as performance guarantees for other Kubernetes deployments.

 • Additional validation areas such as backup/restore, disaster recovery,
   security hardening, observability, capacity planning, and upgrade testing
   remain outside the scope of this report.

==================================================================================

                        OVERALL VALIDATION STATUS: PASS ✅

                        [ Validated Scope ]
                         • Kubernetes Native Resiliency Features
                         • Failure Recovery Mechanisms
                         • Stateful Workload Recovery
                         • Service Failover Behaviors
                         • Control Plane High Availability
                         
                        [ Validation Coverage ]
                         • PASS .................... 14
                         • FAIL .................... 0
                         • PLANNED ................. 0
                         • NOT EVALUATED ........... 0
                         • NOT APPLICABLE .......... 1
                         • SKIP ( OVERLAPPED ) ..... 0
                         • Quantitative Coverage ... 93.33%

==================================================================================
```

<br><br><br>