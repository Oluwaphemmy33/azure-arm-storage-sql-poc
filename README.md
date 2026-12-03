# azure-arm-storage-sql-poc
## Goal
Deploy StorageV2 and a free-offer SQL database in Sweden Central using ARM and GitHub Actions. Storage can cost money. SQL free eligibility and region must be verified; never remove free-limit settings to bypass an error. No private endpoints are created.
## Architecture
```mermaid
flowchart TD
 G[GitHub Actions] --> E[Entra service principal]
 E --> S[femi-storage-rg]
 E --> Q[femi-sql-rg]
 S --> B[Storage and private container]
 Q --> D[Logical server and free SQL database]
```
## Setup
1. Inspect both resource groups before using them; use only dedicated empty lab groups or change the names consistently. Never delete a shared group.
2. In Azure Cloud Shell Bash, run `az account list -o table`, then `bash scripts/setup-azure.sh YOUR_SUBSCRIPTION_ID` from the extracted project. You need rights to register providers, create groups, create Entra apps and assign roles. Run setup once. Copy the protected temporary credentials file into GitHub secret AZURE_CREDENTIALS, then delete it. Do not commit it.
3. Create an empty private GitHub repository at https://github.com/new. From this folder run `git init -b main`, `git add .`, `git commit -m "Initial lab"`, `git remote add origin YOUR_REPO_URL`, `git push -u origin main`.
4. Settings > Secrets and variables > Actions > New repository secret: Name AZURE_CREDENTIALS, value the entire credentials JSON. Generate a fresh SQL password locally with `python -c "import secrets; print('Aa9!' + secrets.token_urlsafe(24))"`. Save in a password manager and add as SQL_ADMIN_PASSWORD. Username adminuser is already in the parameter file.
5. Actions > Deploy storage > Run workflow > preview. Inspect What-If, then run again with deploy. Repeat for SQL. Deploy all also supports a target selection. Never proceed if preview shows unexpected changes. The workflow validates and previews again before deploying, but does not pause for approval within a deploy run.
## Manual deployment
From project root in Bash: `bash scripts/deploy.sh storage preview`, then `bash scripts/deploy.sh storage deploy`. For SQL, run `read -rsp 'SQL password: ' SQL_ADMIN_PASSWORD; export SQL_ADMIN_PASSWORD; echo` then `bash scripts/deploy.sh sql preview` and `bash scripts/deploy.sh sql deploy`. Finally `unset SQL_ADMIN_PASSWORD`.
## Understand the code
Template schema defines resource-group deployment syntax. Parameters supply values; variables compute deterministic names; resources declare provider types and API versions; dependsOn ensures the child follows its parent. Outputs return resource names. See each workload README. The YAML on/workflow_dispatch defines manual triggers; inputs choose mode; jobs run on temporary Ubuntu runners; uses invokes checkout and Azure login; env passes secrets; run invokes Bash. Incremental mode preserves unrelated resources but can reset omitted properties on declared resources. Contributor is a built-in role, not a custom role; it allows management-plane operations but not role assignments or automatic data access.
## Verify
`bash scripts/verify.sh storage` and `bash scripts/verify.sh sql`. In portal inspect storage Networking, Configuration and Containers; inspect SQL Compute + storage and confirm free offer and pause behavior. Check deployment history with `az deployment group list -g femi-sql-rg -o table`; operations with `az deployment operation group list -g femi-sql-rg -n sql-poc`.
## Functional tests (optional)
Public network access is disabled. To test SQL from your computer, temporarily enable selected public access on the SQL server, add only your current public IPv4 as start and end firewall IP, connect with SSMS using SQL authentication and adminuser, select femi-sqldb01, run `SELECT DB_NAME();` then run sample.sql. Remove the firewall rule and disable public network access afterwards. Never allow all Azure services or all IPs. Disconnect SSMS to permit idle pause. For storage, an authorised administrator must assign your user Storage Blob Data Contributor at the account scope; temporarily enable selected networks and add only your IP, upload and download a small test file via Storage Explorer using Entra authentication, then remove the IP and disable public network access. Remove temporary data role if no longer needed. Management-plane verification does not prove data connectivity.
## Troubleshooting
AuthorizationFailed: check group-scoped role assignments and propagation. Invalid client secret: replace expired credentials securely. MissingSubscriptionRegistration: register Microsoft.Sql or Microsoft.Storage. RequestDisallowedByPolicy: inspect policy details and tags. InvalidTemplate: check parameter names and JSON. Free offer unavailable: inspect subscription eligibility, regional restrictions and existing free database count; stop, never fall back to paid. Network denied: expected with public access disabled; use temporary restricted access as above. Workflow not found: check .github/workflows on main. Missing secret: verify exact names. Inspect deployment operations before retrying uncertain failures.
## Exercises
Change container name, add a second private container, change tags, add a non-sensitive output, create a separate validation job. Preview each change; incremental mode will not remove old containers automatically.
## Cleanup
Only if both groups are dedicated to this lab: `bash scripts/cleanup.sh`. Remove dedicated app registration and service principal via Entra after checking its identity and role assignments; delete GitHub secrets. Storage charges may persist until deletion. See https://learn.microsoft.com/en-us/azure/azure-sql/database/free-tier and https://learn.microsoft.com/en-us/azure/templates/.
