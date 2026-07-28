# GitLab CI/CD Pipeline Explanation — Environment-Safe Terraform Delivery

## Purpose

This document explains how one GitLab CI/CD pipeline file can safely handle multiple Terraform deployment paths:

- Validation for all code changes
- Development planning and deployment after changes reach `main`
- Production planning and deployment only from a version tag
- Manual approval before production deployment

The main goal is to prevent a development change from accidentally modifying Azure production infrastructure.

## One Pipeline File, Multiple Paths

A single `.gitlab-ci.yml` file can contain multiple jobs.

GitLab does not run every job for every pipeline.

The `rules:` section decides which jobs are included based on how the pipeline started:

```text
Feature branch push
Merge request
Push to main
Version tag push
Manual pipeline trigger
Scheduled pipeline
```

The pipeline file is a delivery policy.

It defines which actions are allowed for each source of code change.

## Pipeline Stages

```yaml
stages:
  - validate
  - plan
  - deploy
```

GitLab runs stages in this order:

```text
validate
    │
    ▼
plan
    │
    ▼
deploy
```

Jobs in a later stage only begin after all relevant jobs in the previous stage pass.

## Pipeline Jobs

```text
terraform_validate
plan_dev
deploy_dev
plan_prod
deploy_prod
```

Each job has a specific role.

| Job | Stage | Purpose |
|---|---|---|
| `terraform_validate` | `validate` | Check Terraform formatting and configuration |
| `plan_dev` | `plan` | Generate the development Terraform plan |
| `deploy_dev` | `deploy` | Apply the approved development plan |
| `plan_prod` | `plan` | Generate the production Terraform plan |
| `deploy_prod` | `deploy` | Apply the approved production plan manually |

## Terraform Validation Job

```yaml
terraform_validate:
  stage: validate
  image: hashicorp/terraform:1.9
  script:
    - terraform fmt -check -recursive
    - terraform init -backend=false
    - terraform validate
```

This job has no `rules:` section.

Therefore, it runs in every normal pipeline:

```text
Feature branch push
Merge request pipeline
Push to main
Version tag push
```

The job runs three safe commands:

```bash
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
```

| Command | Purpose |
|---|---|
| `terraform fmt -check -recursive` | Checks that Terraform code follows standard formatting |
| `terraform init -backend=false` | Downloads provider and module requirements without connecting to Azure remote state |
| `terraform validate` | Checks Terraform syntax and internal configuration consistency |

This job does not run `terraform plan` or `terraform apply`.

It does not need Azure credentials.

It cannot create, update, or delete Azure resources.

## Development Plan Job

```yaml
plan_dev:
  stage: plan
  image: hashicorp/terraform:1.9
  rules:
    - if: '$CI_COMMIT_BRANCH == "main"'
  environment:
    name: development
```

This rule means:

```text
Run plan_dev only when code is pushed to the main branch.
```

The job should use only development configuration:

```text
Development backend key:
envs/dev/platform.tfstate

Development variable file:
environments/dev/terraform.tfvars

Development Azure identity:
Permissions limited to development resources
```

The development plan job should never use:

```text
Production state key
Production Resource Group
Production subscription
Production Azure identity
Production credentials
```

## Development Deployment Job

```yaml
deploy_dev:
  stage: deploy
  rules:
    - if: '$CI_COMMIT_BRANCH == "main"'
  environment:
    name: development
```

This job runs only after `plan_dev` succeeds on a push to `main`.

The desired workflow is:

```text
Push to main
    │
    ▼
terraform_validate
    │
    ▼
plan_dev
    │
    ▼
deploy_dev
```

In the incident-lab example, `deploy_dev` contains only `echo` commands.

It does not run a real Terraform apply.

In a real development environment, it would run:

```bash
terraform apply dev.tfplan
```

The job must authenticate with a development-only Azure identity.

That identity must not have Azure permissions in staging or production.

## Production Plan Job

```yaml
plan_prod:
  stage: plan
  image: hashicorp/terraform:1.9
  rules:
    - if: '$CI_COMMIT_TAG =~ /^v\d+\.\d+\.\d+$/'
  environment:
    name: production
```

This rule means:

```text
Run plan_prod only when a Git tag matches vMAJOR.MINOR.PATCH.
```

Examples that match:

```text
v1.0.0
v1.2.5
v10.20.3
```

Examples that do not match:

```text
main
feature/private-dns
release-candidate
v1.0
version-1.0.0
```

A production plan is created only after a version tag is pushed:

```bash
git tag v1.0.0
git push origin v1.0.0
```

The production plan must use only production configuration:

```text
Production backend key:
envs/prod/platform.tfstate

Production variable file:
environments/prod/terraform.tfvars

Production Azure identity:
Permissions limited to production resources
```

A normal push to `main` cannot trigger the production plan.

## Production Deployment Job

```yaml
deploy_prod:
  stage: deploy
  rules:
    - if: '$CI_COMMIT_TAG =~ /^v\d+\.\d+\.\d+$/'
  when: manual
  allow_failure: false
  environment:
    name: production
```

This job appears only for a valid release tag.

It does not start automatically because:

```yaml
when: manual
```

GitLab displays a manual **Play** button.

An approved user must intentionally start the production deployment.

```yaml
allow_failure: false
```

This means that once the deployment is manually started, it is required.

If the production deployment fails, the GitLab pipeline is marked as failed.

The production environment should also be configured as a GitLab **protected environment**.

Example GitLab configuration:

```text
Settings → CI/CD → Protected environments

Environment: production
Allowed to deploy: Maintainers only
```

Production Azure credentials should be protected and scoped only to the `production` environment.

## Possible Pipeline Results

### Feature Branch Push

Example:

```bash
git checkout -b feature/private-dns
git push origin feature/private-dns
```

Jobs that run:

```text
terraform_validate
```

Jobs that do not run:

```text
plan_dev
deploy_dev
plan_prod
deploy_prod
```

Reason:

```text
The branch is not main.
The pipeline is not a valid version tag.
```

This is safe because feature branches validate Terraform but cannot deploy Azure infrastructure.

---

### Merge Request Pipeline

Example:

```text
feature/private-dns → main
```

With the current example, jobs that run:

```text
terraform_validate
```

Jobs that do not run:

```text
plan_dev
deploy_dev
plan_prod
deploy_prod
```

A mature shift-left pipeline can add the following checks for merge requests:

```text
terraform fmt
terraform validate
terraform test
Trivy IaC scan
Secret scan
Terraform plan without apply
```

Merge request pipelines must never receive production credentials or run `terraform apply`.

---

### Push to Main

Example:

```bash
git push origin main
```

Jobs that run:

```text
terraform_validate
        │
        ▼
plan_dev
        │
        ▼
deploy_dev
```

Jobs that do not run:

```text
plan_prod
deploy_prod
```

Reason:

```text
The branch is main.
No version tag is present.
```

This is the development deployment path.

---

### Valid Release Tag Push

Example:

```bash
git tag v1.0.0
git push origin v1.0.0
```

Jobs that run:

```text
terraform_validate
        │
        ▼
plan_prod
        │
        ▼
deploy_prod (manual approval required)
```

Jobs that do not run:

```text
plan_dev
deploy_dev
```

The production deployment is paused until an authorized user manually starts it.

---

### Invalid Tag Push

Example:

```bash
git tag release-candidate
git push origin release-candidate
```

Jobs that run:

```text
terraform_validate
```

Jobs that do not run:

```text
plan_dev
deploy_dev
plan_prod
deploy_prod
```

Reason:

```text
release-candidate does not match the required v1.2.3 version tag pattern.
```

## Visual Summary

```text
Feature branch or merge request
└── terraform_validate only


Push to main
└── terraform_validate
    └── plan_dev
        └── deploy_dev


Push valid version tag: v1.2.3
└── terraform_validate
    └── plan_prod
        └── deploy_prod
            └── Manual approval required
```

## Why Plan Artifacts Matter

GitLab jobs run in separate, temporary environments.

This means a Terraform plan created in `plan_dev` does not automatically exist inside `deploy_dev`.

The plan must be saved as an artifact.

Example:

```yaml
plan_dev:
  artifacts:
    paths:
      - incidents/02-wrong-azure-environment-targeted/fixed/dev.tfplan
    expire_in: 1 day
```

The deployment job must download the plan artifact:

```yaml
deploy_dev:
  needs:
    - job: plan_dev
      artifacts: true
```

The same pattern applies to production:

```text
plan_prod creates prod.tfplan
deploy_prod downloads the exact prod.tfplan artifact
deploy_prod applies the reviewed plan
```

This ensures the approved plan is the same plan that is deployed.

## Security Controls

This pipeline design supports defence in depth:

```text
1. Feature branches validate only
2. Main branch can deploy only to development
3. Version tags create production plans
4. Production deployment requires manual approval
5. Protected GitLab environments limit who can deploy
6. Environment-scoped variables limit credential exposure
7. Separate Azure identities limit Azure permissions
8. Separate backend state keys isolate environments
9. Plan artifacts support review and repeatability
```

## Key Lesson

A pipeline job name does not secure an Azure environment.

Real protection comes from:

```text
Separate Terraform state
Separate variable files
Separate Azure identities
Least-privilege RBAC
Branch and tag rules
Protected production environments
Manual approval
Reviewed Terraform plan artifacts
```