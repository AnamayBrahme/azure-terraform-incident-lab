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