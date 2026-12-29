# Terraform Variables, Expressions, and Functions

A useful Terraform engineer understands not only resource arguments, but also how configuration values are declared, validated, combined, and passed between modules.

## Variable Declarations

```hcl
variable "location" {
  type        = string
  description = "Azure region"
  default     = "Central India"
  nullable    = false

  validation {
    condition     = contains(["Central India", "East US"], var.location)
    error_message = "Location must be Central India or East US."
  }
}
```

Variable declarations belong in reusable modules. Environment-specific values belong in `.tfvars` files or pipeline variables.

```bash
terraform plan -var-file="env/prod.tfvars"
```

## Variable Precedence

Common precedence, from lowest to highest for values that Terraform accepts:

1. Variable `default`
2. `terraform.tfvars`
3. `*.auto.tfvars` in lexical filename order
4. `-var-file` arguments
5. `-var` command-line arguments
6. Environment variables such as `TF_VAR_location`

Keep precedence simple and document the source of environment values. In CI/CD, pipeline variable values can be mapped to `TF_VAR_*` or passed through an explicit `-var-file`.

## Variable Types

| Type | Example | Typical use |
|---|---|---|
| `string` | `"Central India"` | Names, regions, IDs |
| `number` | `2` | Counts, sizes, replicas |
| `bool` | `true` | Feature switches |
| `list(string)` | `["10.0.1.0/24"]` | Ordered values |
| `set(string)` | `toset(["dev", "prod"])` | Unordered unique values |
| `map(string)` | `{ env = "prod" }` | Key/value configuration |
| `object({...})` | VM configuration | Related typed fields |
| `tuple([...])` | `["Standard", 2]` | Fixed mixed-type positions |
| `any` | `var.config` | Avoid unless heterogeneous input is intentional |

Prefer `object` values with `optional()` fields for complex resource configuration.

```hcl
variable "subnets" {
  type = map(object({
    address_prefixes = list(string)
    private_endpoint_network_policies = optional(string, "Disabled")
  }))
}
```

## Locals

Locals calculate values or reduce repeated expressions:

```hcl
locals {
  environment = lower(var.environment)
  common_tags = {
    Environment = local.environment
    ManagedBy   = "Terraform"
  }
}
```

Use locals for readability and reuse. Do not use them to hide a design that should be an explicit input.

## Essential Expressions

### Conditional

```hcl
deployment_sku = var.environment == "prod" ? "Standard" : "Basic"
```

### `for` expressions

```hcl
vm_names = { for vm in var.vms : vm.name => vm.size }
```

### Splat

```hcl
subnet_ids = azurerm_subnet.example[*].id
```

### Dynamic blocks

Use dynamic blocks only when the provider schema genuinely requires repeated nested blocks:

```hcl
dynamic "ip_configuration" {
  for_each = var.ip_configurations
  content {
    name                          = ip_configuration.value.name
    private_ip_address_allocation = ip_configuration.value.allocation
  }
}
```

## Useful Functions

| Purpose | Functions |
|---|---|
| String | `format`, `lower`, `upper`, `replace`, `trim`, `join`, `split` |
| Collection | `concat`, `merge`, `flatten`, `keys`, `values`, `tolist`, `toset`, `tomap` |
| Lookup | `lookup`, `try`, `can`, `contains` |
| Numeric | `max`, `min`, `sum`, `ceil`, `floor` |
| Type conversion | `tostring`, `tonumber`, `tobool`, `tolist`, `tomap` |
| Encoding | `base64encode`, `base64decode`, `jsonencode`, `jsondecode` |
| Filesystem | `file`, `filebase64`, `templatefile`, `fileset` |

Prefer `try()` for defaults on nested optional provider values and `can()` inside validation. Avoid excessive indexing of optional values because it can hide the real configuration error.

## Sensitive Values

```hcl
variable "admin_password" {
  type      = string
  sensitive = true
}

output "client_secret" {
  value     = azurerm_key_vault_secret.example.value
  sensitive = true
}
```

`sensitive` prevents normal CLI display in many locations, but it does not encrypt state or make state safe. Use Key Vault, pipeline secret variables, or workload identity rather than committing credentials.
