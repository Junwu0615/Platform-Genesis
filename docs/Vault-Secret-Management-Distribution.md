## *⭐ Vault Secret Management & Distribution ⭐*

<br>

### *A.　Scenario & Objective*
```
Scenario Description
 • Issue PostgreSQL login credentials on demand through the Vault Database Secrets Engine. 
   Verify that the application obtains and uses them, and observe the role after lease expiration.

Implementation Mechanism
 • Technology stack: HashiCorp Vault + PostgreSQL + Python ( Script-based Validation )
 • Core Workflow:
   1. Periodic credential requests: The test script periodically requests credentials from Vault, which uses
      its database plugin to create short-lived PostgreSQL accounts with a time to live ( TTL ).
   2. Automated revocation and cleanup:
      The role remains after the application closes its connection. Vault initiates cleanup after the lease expires.
   3. Change monitoring and verification:
      The monitoring script concurrently inspects the PostgreSQL system views ( pg_roles / pg_stat_activity )
      to verify the dynamic account lifecycle in real time: creation → use → automatic deletion.

Expected Outcomes and Verification
 • Dynamic Credentials:
   Verify that Vault generates a different username and password on demand for each request in place of shared static credentials.
 • Lifecycle Management:
   Poll pg_roles to verify that the tested role appears after issuance and disappears from a subsequent poll after lease expiration.
```

<br>

### *B.　Architecture & Verification Flow*
> *Read from Top to Bottom ↓ | Arrows Indicate the Course of Events | MVP Validation Pipeline*

```mermaid
sequenceDiagram
    autonumber
    participant S1 as Script A ( Requester )
    participant V as HashiCorp Vault
    participant DB as PostgreSQL ( DB )
    participant S2 as Script B ( Monitor )

    Note over S1, DB: Phase 1: Dynamic Credential Provisioning and Just-in-Time Requests
    S1->>V: Call the API to request temporary credentials<br/>( GET /v1/database/creds/dynamic-app-role )
    V->>DB: Create the role with the database password expiration set to infinity
    DB-->>V: Confirm successful role creation
    V-->>S1: Return the dynamic username, password, and lease information
    S1->>DB: Connect with the dynamic credentials and run a query ( SELECT )
    S1->>DB: Disconnect explicitly once the application operation finishes

    Note over S1, DB: Phase 2: Background Audit Polling and Automated Cleanup
    S2->>DB: Query the system catalog<br/>( SELECT * FROM pg_roles WHERE rolname LIKE v-token-% )
    DB-->>S2: Return the current dynamic account records
    Note over V, DB: TTL elapses and the lease expires
    V->>DB: Initiate role cleanup after lease expiration
    DB-->>S2: A subsequent pg_roles poll finds no matching tested role
```

<br><br>

#### *★　Phase 1 : Dynamic Credential Provisioning & Vault Integration*
> *Verify the basic connectivity configuration of the Vault Database Secrets Engine and use the test script to submit the first dynamic credential request.*

<details>
<summary><b><i>　Detail </i></b></summary>
<ul>

```
 • [In-container configuration] Enable the Database Secrets Engine.
   vault secrets enable database
   
 • [In-container configuration] Configure the PostgreSQL connection.
   vault write database/config/postgresql-prod \
       plugin_name=postgresql-database-plugin \
       allowed_roles="dynamic-app-role" \
       connection_url="postgresql://{{username}}:{{password}}@postgresql-homelab-test.databases-homelab-test.svc.cluster.local:5432/pgdatabase?sslmode=disable" \
       username="pguser" \
       password="pgsecretpassword"
   # ✅ Expected response: Success! Data written to: database/config/postgresql-prod
       
 • [In-container configuration] Create the dynamic role with a TTL.
   vault write database/roles/dynamic-app-role \
       db_name=postgresql-prod \
       creation_statements="CREATE ROLE \"{{name}}\" WITH LOGIN PASSWORD '{{password}}' VALID UNTIL 'infinity'; GRANT SELECT ON ALL TABLES IN SCHEMA public TO \"{{name}}\";" \
       default_ttl="2m" \
       max_ttl="5m"
   # ✅ Expected response: Success! Data written to: database/roles/dynamic-app-role

 • Start the in-cluster Vault pipeline in K3s.
   make open-pipeline

 • Run the script to request temporary credentials from Vault and briefly connect.
   python3 request_secret.py
   
 • Observed behavior
   - The script calls the Vault API at v1/database/creds/dynamic-app-role.
   - It receives a randomly generated username (ex: v-token-xxx) and password.
   - It immediately connects to PostgreSQL with those credentials, runs a simple query, and explicitly disconnects.
```

</ul>
</details>

#### *★　Phase 2 : Real-time Role Auditing & Monitoring*
> *Use the second script to observe account creation and removal in real time, verifying the dynamic credential lifecycle within the MVP scope.*

<details>
<summary><b><i>　Detail </i></b></summary>
<ul>

```
 • Start the database role monitoring script.
   python3 monitor_roles.py
   
 • Core monitoring SQL
   SELECT rolname, rolvaliduntil FROM pg_roles WHERE rolname LIKE 'v-token-%';
   
 • Observations
   - When Script A makes a request, the monitor immediately displays a new v-token-xxx record.
   - After Script A disconnects and the TTL expires, the monitor observes the record disappear from pg_roles.
   - In the final run, the connection closed at approximately 00:05:10. 
     The role was still visible at 00:07:08 and the 00:07:09 poll returned no matching role. 
     Vault's default and maximum TTLs were 2m and 5m, respectively.
```

</ul>
</details>

<br><br>

### *C.　MVP Verification Summary*

<details>
<summary><b><i>　🎬　Demo </i></b></summary>
<ul>

![GIF](../assets/gif/Dynamic-Secret-Injection.gif)

</ul>
</details>

| **Validation Step** | **Action Performed** | **Expected Result** | **Status** |
|:--|:--|:--|:--|
| *1.　Request* | *Script A requests credentials from Vault* | *Vault returns short-lived dynamic credentials* | *✅ PASS* |
| *2.　Connect* | *Use the dynamic credentials to access PostgreSQL* | *Establish the connection and complete the data operation* | *✅ PASS* |
| *3.　Audit* | *Script B polls the pg_roles view* | *Observe the dynamic account appear immediately* | *✅ PASS* |
| *4.　Revoke* | *Continue polling after disconnecting until the lease expires* | *Observe the tested role disappear* | *✅ PASS* |

> Validation covered the tested role's credential request, login and query, and polling observations. Renewal, explicit revocation, organizational compliance, and the long-term proportion of orphaned accounts were not evaluated.

<br><br><br>