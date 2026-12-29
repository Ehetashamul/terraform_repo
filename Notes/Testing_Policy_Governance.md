# Terraform Testing, Policy, and Governance

Terraform quality has four layers:

1. Syntax and formatting
2. Provider/resource validation
3. Automated tests and policy checks
4. Human and operational review

## Testing Pyramid

```text
Production smoke tests
  |
  | small set, real identity and read-only checks
  v
Terraform integration tests
  |
  | deploy temporary infrastructure
  v
Terraform native tests / unit-style mocks
  |
  v
fmt -> validate -> lint -> security -> policy
```

Use ephemeral test environments. Integration tests must clean up resources, budgets, and state.

## Native Terraform Tests

Terraform test files use `.tftest.hcl` and can validate behavior without always creating infrastructure:

```hcl
run "validates_common_tags" {
  command = plan

  variables {
    environment = "prod"
  }

  assert {
    condition     = local.common_tags.ManagedBy == "Terraform"
    error_message = "ManagedBy tag must be Terraform."
  }
}
```

Run:

```bash
terraform test
```

Tests should cover:

- Variable validation and invalid input
- `for_each` key stability
- Conditional resource counts
- Module outputs
- Lifecycle and naming logic
- Security defaults
- Tagging and naming conventions

Mocking/provider support depends on Terraform and provider versions. A plan test can catch HCL/module behavior, while an integration test verifies provider/API behavior.

## Static Security Scans

Recommended pipeline sequence:

```bash
terraform fmt -check -recursive
terraform validate
tflint --recursive
trivy config .
gitleaks git --redact
infracost breakdown --path=tfplan.binary
```

Use pinned, maintained tool versions and keep ignore/suppression entries short-lived and reviewed.

## Policy as Code

Policy validates expected organization rules:

- Production resources require approved tags.
- Public IP exposure requires approval.
- Storage must use HTTPS-only and approved network modes.
- VMs must use approved SKUs/regions.
- Databases must use encryption and backup policies.
- Terraform state must use an approved backend.
- Resources must be in approved subscriptions.

Azure Policy can enforce cloud configuration after deployment. Terraform pre-plan checks can catch it earlier.

Typical enforcement points:

```text
Terraform code
  -> pre-plan lint/security/policy
  -> plan artifact review
  -> Azure Policy
  -> deployment approval
  -> post-deployment compliance
```

## Preconditions and Postconditions

Use resource/data source checks for assumptions that should be validated while Terraform evaluates the graph:

```hcl
resource "azurerm_subnet" "example" {
  # resource arguments

  lifecycle {
    precondition {
      condition     = can(cidrhost(var.address_prefix, 0))
      error_message = "address_prefix must be a valid CIDR."
    }
  }
}
```

Use preconditions for input/provider/state assumptions. Use postconditions for provider-reported values that must meet a contract.

For non-failing informational checks, use `check` blocks.

## Governance Rules

- Pin module/provider/Terraform versions.
- Use module ownership and code owner approval.
- Review breaking provider/module upgrades in non-production first.
- Separate environment subscriptions and state.
- Require protected branches and production approvals.
- Enforce Azure RBAC, storage controls, and state restrictions.
- Log plan and apply operations.
- Keep audit evidence and pipeline run IDs.
- Revoke/rotate credentials after personnel or incident changes.
- Use naming and tagging standards.

## Version Upgrade Procedure

```text
Review release notes/changelog
  -> isolate provider/Terraform/module upgrade
  -> terraform init -upgrade
  -> update lock file deliberately
  -> fmt/validate/lint/test
  -> plan dev/qa
  -> review create/update/replace/destroy actions
  -> promote through environment approvals
  -> plan prod
  -> apply
  -> verify
```

Commit `.terraform.lock.hcl` for reproducible provider selection. Review lock-file changes because provider upgrades can alter plans.
