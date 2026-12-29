# Terraform CI/CD and Production Workflow

Every Terraform change should follow a controlled workflow that makes plans reviewable and applies reproducible.

## Standard Workflow

```text
Checkout
  -> terraform fmt -check
  -> terraform init
  -> terraform validate
  -> TFLint
  -> secret and security scans
  -> terraform plan -out=tfplan
  -> policy and cost review
  -> approval
  -> terraform apply tfplan
  -> post-apply verification
```

Do not run a second unreviewed `terraform plan` between plan and apply. Apply the exact saved plan that was approved.

## Recommended Pipeline Structure

### Pull Request or Merge Check

```text
checkout
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
tflint --init
tflint --recursive
gitleaks dir .
trivy config .
infracost breakdown --path=.
terraform plan
publish summary/artifacts
```

`terraform init -backend=false` is useful for syntax/initialization checks only. A plan or apply stage must initialize the real backend and authenticate to Azure.

### Apply Stage

```text
checkout exact approved commit
authenticate using OIDC/managed identity
terraform init
terraform plan -out=tfplan
review plan
terraform apply tfplan
post-deployment health checks
```

For state isolation, use a separate state key/backend for each environment or state boundary:

```text
env/dev/dev.tfstate
env/qa/qa.tfstate
env/stage/stage.tfstate
env/prod/prod.tfstate
```

Do not use Terraform workspaces as the only protection between production and non-production environments.

## Saved Plans

```bash
terraform plan -out=tfplan.binary
terraform show tfplan.binary
terraform apply tfplan.binary
```

Keep plan artifacts in protected pipeline storage and delete them after use. A plan can contain sensitive values, even when the CLI output is redacted.

## Pipeline Exit Codes

```bash
terraform plan -detailed-exitcode
```

Exit codes:

| Code | Meaning |
|---:|---|
| `0` | Success with no changes |
| `1` | Error |
| `2` | Success with changes |

CI tooling should interpret `1` as a pipeline failure and `2` as "requires approval".

## Formatting and Validation

Run:

```bash
terraform fmt -check -recursive
terraform fmt -recursive
terraform validate
terraform providers
terraform graph
```

Use `terraform graph` or `terraform graph -draw-cycles` to investigate dependency structure when necessary.

## Common Production Gates

- Pull request approval
- Required code owners
- Protected branch
- Separate production service connection
- Azure RBAC least privilege
- Backend state lock
- Manual approval
- Plan review
- Policy checks
- Cost threshold review
- Post-apply verification

## Drift Detection

Schedule a read-only plan in CI/CD:

```bash
terraform plan -detailed-exitcode -input=false
```

If it returns `2`, investigate the change:

1. Was it a manual Azure Portal/CLI change?
2. Was it changed by another automation or Terraform state?
3. Is configuration outdated?
4. Is the provider reporting a normal normalization difference?
5. Update Terraform code or reconcile the external change deliberately.

Never automatically apply a drift plan to production without review.

## Safe Deployment Rules

- Separate plan and apply identities.
- Never place state in a regular application repository.
- Pin Terraform, provider, and module versions.
- Use separate state and credentials for production.
- Review destroy actions before approval.
- Limit `-target` and `-replace` to incident/recovery operations.
- Never use `terraform apply -auto-approve` for production unless an approved automated system owns the full safeguards.
- Keep failed deployments and state lock runbooks available.

## Incident Operations

```bash
terraform plan -refresh-only
terraform plan
terraform apply -refresh-only
terraform state list
terraform state show <ADDRESS>
terraform import <ADDRESS> <RESOURCE_ID>
terraform force-unlock <LOCK_ID>
```

Use refresh-only plans to inspect state/infrastructure drift. Use `-replace` or `-target` only with a written recovery reason and peer review. Never use `force-unlock` while another Terraform process is still running.
