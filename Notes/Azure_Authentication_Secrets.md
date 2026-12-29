# Azure Authentication and Secrets for Terraform

Terraform needs an Azure identity to plan and apply infrastructure. The configuration should never contain long-lived Azure credentials.

## Authentication Choices

| Method | Use |
|---|---|
| Azure CLI | Local development and learning |
| Managed identity | Azure-hosted agents or runners |
| Workload identity federation/OIDC | Preferred CI/CD authentication with short-lived tokens |
| Service principal + certificate | Legacy or controlled environments |
| Service principal + client secret | Avoid where OIDC or managed identity is available |

## Azure DevOps OIDC Concept

Configure an Azure service connection using workload identity federation, then authorize a pipeline to use it.

```text
Azure DevOps Pipeline
        |
        | requests short-lived OIDC token
        v
Microsoft Entra ID
        |
        | validates federated credential
        v
Azure service principal/workload identity
        |
        v
Azure Resource Manager
```

Grant only the Azure RBAC roles required by the pipeline. Separate read/plan and apply identities for production if policy requires it.

## AzureRM Provider Configuration

Production pipelines should normally let the provider consume environment-based credentials:

```hcl
provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}
```

Do not place the tenant ID, client ID, client secret, or certificate private key directly in `.tf` files. Use secure pipeline variables and environment variables for credentials that cannot come from managed identity/OIDC.

For multiple subscriptions:

```hcl
provider "azurerm" {
  features {}
  alias           = "prod"
  subscription_id = var.prod_subscription_id
}
```

Pass the aliased provider to modules only when the module has a legitimate multi-subscription design.

## Secret Handling

Recommended sources:

- Microsoft Entra workload identity for Azure API access
- Azure Key Vault for application secrets and certificates
- Azure DevOps secret variables or variable groups for build-time values
- Generated credentials through provider resources only when an application cannot retrieve them directly

Secret handling rules:

- Never commit `*.tfvars` containing passwords or secrets.
- Store the public resource name/ID in normal configuration.
- Store secret values in Key Vault or a secret manager.
- Mark truly sensitive outputs as `sensitive = true`.
- Restrict state and plan artifacts with the same care as secrets.
- Rotate secrets and remove exposed credentials; deleting a commit alone does not invalidate a leaked secret.

## Secret Leakage Prevention

Run secret scanning on both working files and Git history:

```bash
gitleaks git --redact
trufflehog git file://.
```

Use Gitleaks or TruffleHog in CI/CD so that a pipeline fails before an apply occurs.

## State and Plan Security

Remote state and saved plan files can expose values, even if a variable is marked sensitive.

Protect:

- The storage account/container used for state
- State blob read/write permissions
- Saved `.tfplan` files
- Pipeline logs
- Terraform outputs
- Agent work directories
- Terraform debug logs

Use private endpoints or network restrictions where required, encryption at rest, storage versioning/soft delete, RBAC, and short-lived CI/CD identities.
