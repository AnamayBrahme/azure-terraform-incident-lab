# Investigation Runbook — Unexpected Terraform Resource Replacement

## Severity

```text
High for stateful or production resources
```

## Immediate rule

Do not run:

```bash
terraform apply
```

until the replacement is understood and approved.

## Step 1 — Read the plan summary

Look for:

```text
must be replaced
# forces replacement
destroy
delete
-/+
+/-
```

Example:

```text
~ name = "old-name" -> "new-name" # forces replacement
```

## Step 2 — Identify the ForceNew attribute

Identify the exact changed attribute that forces replacement.

Examples:

```text
Azure resource name
Azure region
Resource Group or subscription
Private Endpoint subnet
Immutable resource property
Terraform resource address without a moved block
```

## Step 3 — Assess criticality

Check whether the resource contains or supports:

- Production data
- Application connection strings
- Secrets
- Private Endpoints
- Private DNS
- RBAC assignments
- Diagnostic settings
- Backups
- Monitoring
- Network dependencies
- Downstream application dependencies

## Step 4 — Decide the correct path

| Situation | Correct action |
|---|---|
| Change is unnecessary | Keep the existing property and cancel the replacement |
| Only Terraform label or module address changed | Add a `moved` block |
| Resource property must change but Azure supports update | Modify Terraform for in-place update |
| Azure resource name or immutable property must change | Create and execute a migration plan |
| Critical resource could be destroyed accidentally | Add `prevent_destroy` |

## Step 5 — Review migration requirements

If replacement is required, document:

```text
New resource name
Data migration method
Private Endpoint and DNS recreation
RBAC recreation
Monitoring and diagnostics recreation
Application configuration update
Health check
Cutover plan
Rollback plan
Old resource retirement criteria
```

## Step 6 — Re-run Terraform plan

Run:

```bash
terraform plan
```

Confirm the plan contains only expected actions.

For a pure resource-label refactor, expect:

```text
0 to add, 0 to change, 0 to destroy
```