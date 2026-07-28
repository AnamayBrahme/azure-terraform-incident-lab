# Incident 03 — Terraform Plan Proposes Unexpected Resource Replacement

## Summary

A Terraform plan for a production Azure Storage Account proposes to destroy and recreate the resource.

A developer changed a naming variable as part of a new naming-standard initiative. The change looked harmless, but the Azure Storage Account name is immutable.

Terraform marks the name change as `forces replacement`.

## Environment

```text
Cloud platform: Microsoft Azure
Infrastructure tool: Terraform
Environment: Production
Critical resource: Azure Storage Account
Current Storage Account: stplatformprodweu001
Requested Storage Account: stplatformproductionweu001
```

## Incident Timeline

```text
11:00 — Developer updates the Storage Account naming variable
11:02 — CI/CD pipeline runs terraform plan
11:03 — Terraform reports that the Storage Account must be replaced
11:04 — The production deployment is stopped before apply
11:10 — Platform team investigates the replacement
```

## Impact

If applied, Terraform would remove the existing production Storage Account and create a new one.

Potential impact includes:

- Application downtime
- Data loss if data is not migrated
- Broken storage connection strings
- Broken Azure RBAC assignments
- Broken Private Endpoint and Private DNS configuration
- Broken diagnostic settings and monitoring
- Broken backup and lifecycle policies
- Unexpected production cost

## Objective

Identify why Terraform proposes replacement.

Prevent accidental destruction of the Storage Account.

Document the difference between:

1. Changing a real Azure Storage Account name
2. Renaming only a Terraform resource address

## Scope

- Azure Storage Account lifecycle
- Terraform plan review
- Terraform lifecycle protection
- Terraform moved blocks
- CI/CD plan safety controls

No Azure resources are deployed in this incident lab.