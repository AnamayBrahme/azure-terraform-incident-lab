
## Problem List

### 01 — Terraform State Lock Blocks a Production Deployment

Multiple engineers or CI/CD pipelines use the same Azure remote Terraform backend.

A production deployment fails because the Terraform state file is locked by another process, an interrupted job, or a stale Azure Blob lease.

The challenge is to determine whether the lock is active or stale, avoid unsafe concurrent infrastructure changes, and restore the deployment safely.

---

### 02 — Wrong Azure Environment Is Targeted by the CI/CD Pipeline

A deployment pipeline intended for development accidentally uses production Azure variables, subscription IDs, Resource Group names, or Terraform backend configuration.

The challenge is to separate development, staging, and production configuration safely and ensure production deployments require intentional approval and correct environment selection.

---

### 03 — Terraform Plan Proposes Unexpected Resource Replacement

A small Terraform change causes the plan to destroy and recreate a critical Azure resource such as a Storage Account, Key Vault, App Service, Private Endpoint, or networking component.

The challenge is to identify the attribute that triggers replacement, assess downtime or data-loss risk, modify the Terraform design safely, and prevent destructive changes from reaching production unnoticed.

---

### 04 — Azure Key Vault Secret Appears in Terraform State or CI Logs

An application secret is read from Azure Key Vault or passed through Terraform, but it becomes visible in Terraform state, plan output, CI/CD logs, or a committed variable file.

The challenge is to redesign secret handling so secrets are not committed to Git, exposed in logs, or unnecessarily passed through Terraform variables and outputs.

---

### 05 — Azure Private Endpoint Is Created but DNS Resolution Fails

An Azure Storage Account, Key Vault, or other Azure PaaS service is protected by a Private Endpoint.

The infrastructure deployment succeeds, but an application inside the VNet cannot resolve the service hostname or reaches the public endpoint instead of the private IP address.

The challenge is to configure Azure Private DNS zones, DNS zone links, and Private Endpoint DNS zone groups correctly through Terraform.

---

### 06 — CI/CD Identity Gets `AuthorizationFailed` in Azure

A GitHub Actions, GitLab CI/CD, or Azure DevOps pipeline runs Terraform but fails with an Azure `AuthorizationFailed` error.

The pipeline identity may have no role assignment, an incorrect Azure role, permission at the wrong scope, or an expired credential.

The challenge is to assign the minimum required RBAC role at the correct scope and move toward secretless workload identity or OIDC authentication.

---

### 07 — Manual Azure Portal Change Creates Terraform Drift

An engineer manually changes an Azure resource in the portal, such as an NSG rule, a tag, a firewall rule, or a networking setting.

The next Terraform plan detects drift and wants to reverse the manual change or proposes unexpected modifications.

The challenge is to detect drift, decide whether the manual change should be codified or reverted, and establish Terraform as the source of truth.

---

### 08 — Shared Terraform Module Update Breaks Existing Environments

A shared Terraform module for Azure networking, Resource Groups, Key Vault, or tagging is updated.

The new version changes an input, output, default value, provider version, naming rule, or resource behaviour. Existing development, staging, or production environments fail during plan or apply.

The challenge is to introduce module versioning, compatibility rules, release notes, testing, and safe upgrade paths.

---

### 09 — Application Deployment Succeeds but Fails Health Checks

A CI/CD pipeline successfully deploys a new application container or Azure App Service version.

The deployment appears successful, but `/health` or `/ready` fails because a required configuration value, secret, DNS dependency, storage account, database, or queue is unavailable.

The challenge is to implement pre-deployment validation, health and readiness checks, rollback logic, and infrastructure dependencies through Terraform.

---

### 10 — Production Azure Service Has No Useful Monitoring or Diagnostics

A production incident occurs, but the team cannot identify what happened because Azure diagnostic settings, Log Analytics integration, metrics, alerts, or centralized logs are missing.

The challenge is to provision monitoring and diagnostic settings through Terraform so operational events, platform logs, and workload signals are available before an incident occurs.

## Learning Outcomes

By solving these incidents, this lab will develop practical knowledge in:

- Azure Resource Manager and Azure RBAC
- Terraform remote state, locking, imports, and drift management
- Terraform modules, versioning, variables, outputs, and lifecycle safety
- Azure networking, NSGs, Private Endpoints, and Private DNS
- Azure Key Vault and secure secret-handling practices
- CI/CD environment isolation and deployment controls
- GitHub Actions and GitLab CI/CD identity management
- Health checks, readiness checks, rollback design, and automation
- Azure Monitor, Log Analytics, diagnostics, and alerting
- Production incident analysis and preventive Infrastructure as Code controls

## Planned Progress

Each incident will be completed individually.

The expected workflow for every problem is:

```text
1. Understand the production scenario
2. Review the symptoms and impact
3. Investigate the likely cause
4. Reproduce the issue safely in Terraform code
5. Implement the Terraform remediation
6. Validate the configuration and expected behaviour
7. Document prevention controls
8. Write a short LinkedIn post describing the lesson
```

## Safety Boundary

This lab will avoid unnecessary cloud spending.

Most incidents will use:

```bash
terraform fmt
terraform init -backend=false
terraform validate
```

Azure login, `terraform plan`, `terraform apply`, and `terraform destroy` will be used only where a scenario explicitly needs a small, disposable Azure test environment.

No real secrets, production subscription IDs, customer data, personal IP addresses, state files, or private keys will be committed to this repository.