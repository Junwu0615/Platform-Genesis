## *⭐ Vault 機密管理與分發 ⭐*

<br>

### *A.　情境與驗證目標*
```
情境說明
 • 以 Vault Database Secrets Engine 按需發行 PostgreSQL 登入憑證，
   驗證應用取得、使用與到期後的角色狀態。

實作機制
 • 技術堆疊：HashiCorp Vault + PostgreSQL + Python（以指令碼驗證）
 • 核心流程:
   1. 定期請求動態憑證：測試指令碼定期向 Vault 申請憑證，Vault 透過
      資料庫外掛在 PostgreSQL 中自動建立具有存留時間（TTL）的短效帳號。
   2. 自動撤銷與清理：
      應用關閉連線後角色仍存在；Vault 租約到期後啟動回收。
   3. 異動稽核與驗證：
      同步透過監控指令碼檢視 PostgreSQL 系統檢視表 ( pg_roles / pg_stat_activity )，
      即時驗證資料庫動態帳號的【 新增 】➔【 使用 】➔【 自動刪除 】生命週期完整性。

預期結果與驗證目標
 • 動態憑證： 驗證 Vault 能依據請求即時產生不同帳號密碼，而非共用同一組靜態憑證。
 • 生命週期管理： 輪詢 pg_roles，驗證受測角色會在發行後出現，並在租約到期後的輪詢中消失。
```

<br>

### *B.　架構與驗證流程*
> *由上往下閱讀 ↓｜箭頭表示事件順序｜MVP 驗證流程*

```mermaid
sequenceDiagram
    autonumber
    participant S1 as 指令碼 A（請求端）
    participant V as HashiCorp Vault
    participant DB as PostgreSQL ( DB )
    participant S2 as 指令碼 B（監控端）

    Note over S1, DB: 階段 1：佈建並即時請求動態憑證
    S1->>V: 呼叫 API 索取短效憑證<br/>( GET /v1/database/creds/dynamic-app-role )
    V->>DB: 建立角色，DB 密碼期限為 infinity
    DB-->>V: 帳號建立成功 : 回應建立成功
    V-->>S1: 回傳動態帳號、密碼與租約資訊
    S1->>DB: 使用動態憑證登入並執行查詢 ( SELECT )
    S1->>DB: 業務操作結束後主動中斷連線

    Note over S1, DB: 階段 2：背景稽核輪詢與自動回收生命週期
    S2->>DB: 查詢系統表<br/>( SELECT * FROM pg_roles WHERE rolname LIKE v-token-% )
    DB-->>S2: 即時捕捉 ：回傳目前存在的動態帳號紀錄
    Note over V, DB: TTL 逾時 / 租約到期
    V->>DB: 租約到期後啟動角色回收
    DB-->>S2: 後續 pg_roles 輪詢找不到受測角色
```

<br><br>

#### *★　階段 1：動態憑證佈建與 Vault 整合*
> *本階段驗證 Vault Database Secrets Engine 的基礎連線設定，並透過測試指令碼發起第一次的動態帳號索取。*

<details>
<summary><b><i>　詳細步驟 </i></b></summary>
<ul>

```
 • [容器內設定] 啟用 Database Secrets Engine
   vault secrets enable database

 • [容器內設定] 設定 PostgreSQL 連線
   vault write database/config/postgresql-prod \
       plugin_name=postgresql-database-plugin \
       allowed_roles="dynamic-app-role" \
       connection_url="postgresql://{{username}}:{{password}}@postgresql-homelab-test.databases-homelab-test.svc.cluster.local:5432/pgdatabase?sslmode=disable" \
       username="pguser" \
       password="pgsecretpassword"
   # ✅ 預期回應 : Success! Data written to: database/config/postgresql-prod

 • [容器內設定] 建立具備 TTL 的動態角色
   vault write database/roles/dynamic-app-role \
       db_name=postgresql-prod \
       creation_statements="CREATE ROLE \"{{name}}\" WITH LOGIN PASSWORD '{{password}}' VALID UNTIL 'infinity'; GRANT SELECT ON ALL TABLES IN SCHEMA public TO \"{{name}}\";" \
       default_ttl="2m" \
       max_ttl="5m"
   # ✅ 預期回應 : Success! Data written to: database/roles/dynamic-app-role

 • 啟動 K3s 叢集內部 Vault 管道
   make open-pipeline

 • 執行指令碼向 Vault 索取短效憑證並進行短暫連線
   python3 request_secret.py

 • 運作行為
   - 指令碼呼叫 Vault API 取得 v1/database/creds/dynamic-app-role
   - 取得一組隨機產生的 使用者名稱（例如 v-token-xxx）與密碼
   - 立即使用該組帳密登入 PostgreSQL 進行簡單查詢，隨即主動斷開連線
```

</ul>
</details>

#### *★　階段 2：即時角色稽核與監控*
> *本階段利用第二支監控指令碼，即時捕捉資料庫中帳號的建立與消滅，驗證最小 MVP 下動態憑證的生命週期。*

<details>
<summary><b><i>　詳細步驟 </i></b></summary>
<ul>

```
 • 啟動資料庫角色監控指令碼
   python3 monitor_roles.py

 • 監控核心 SQL 邏輯
   SELECT rolname, rolvaliduntil FROM pg_roles WHERE rolname LIKE 'v-token-%';

 • 觀察結果
   - 當 指令碼 A 發起請求時，監控端立即捕捉到畫面上新增一筆 v-token-xxx 記錄
   - 當 指令碼 A 斷線且 TTL 到期後，監控端即時捕捉到該筆記錄自 pg_roles 中被徹底刪除
   - 最後一輪約 00:05:10 斷線，00:07:08 角色仍存在，00:07:09 輪詢已無符合角色。2m／5m 為 Vault 預設／最大 TTL。
```

</ul>
</details>

<br><br>

### *C.　MVP 驗證摘要*

<details>
<summary><b><i>　🎬　示範 </i></b></summary>
<ul>

![GIF](../../assets/gif/Dynamic-Secret-Injection.gif)

</ul>
</details>

| **驗證步驟** | **執行動作** | **預期結果** | **狀態** |
|:--|:--|:--|:--|
| *1.　請求* | *指令碼 A 請求 Vault 產生憑證* | *成功回傳短效動態帳密* | *✅ PASS* |
| *2.　連線* | *使用動態帳密存取 PostgreSQL* | *順利建立連線並完成資料操作* | *✅ PASS* |
| *3.　稽核* | *指令碼 B 輪詢 pg_roles 檢視表* | *觀察到動態帳號即時新增* | *✅ PASS* |
| *4.　撤銷* | *斷線後持續輪詢至租約到期* | *觀察到受測角色消失* | *✅ PASS* |

> 驗證範圍限受測角色的請求、登入查詢與輪詢觀察。續租、明確撤銷、組織合規及長期孤兒帳號比例未驗證。

<br><br><br>