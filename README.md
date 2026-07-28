# Azure Terraform Incident Lab

A portfolio repository of realistic Azure Infrastructure-as-Code incidents, Terraform remediations, and prevention controls.

Each incident models a common production problem: an insecure configuration, unexpected Terraform behaviour, failed deployment, state issue, governance gap, or cloud networking fault.

The goal is not to build one large platform. The goal is to practise how a DevOps or Cloud Engineer investigates an operational problem, implements a safe Terraform fix, validates the change, and prevents recurrence.

## Incident format

Every incident contains:

- `scenario.md` — business context, symptom, impact, and investigation approach
- `broken/` — intentionally unsafe or faulty Terraform configuration
- `fixed/` — corrected Terraform configuration
- `postmortem.md` — root cause, remediation, prevention, and lessons learned
- `evidence/` — sanitized validation output, plan excerpts, diagrams, or screenshots

| Incident | Azure area | Status |
|---|---|---|
| 01 — Terraform state lock blocks production deployment | Remote state and CI/CD safety | Complete |
| 02 — Wrong Azure environment targeted by CI/CD | Environment isolation and deployment safety | Complete |
| 03 — Terraform plan proposes unexpected resource replacement | Lifecycle and change safety | Complete |
| 04 — Azure Key Vault secret appears in state or CI logs | Secrets management and Managed Identity | Complete |
| 05 — Azure Private Endpoint is created but DNS resolution fails | Private networking and DNS | Complete |