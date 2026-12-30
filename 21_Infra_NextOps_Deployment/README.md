# NextOps Infrastructure

Terraform configuration for the NextOps development, QA, and production environments on Azure.

## Repository layout

```text
modules/
  azurerm_resource_group/
  azurerm_virtual_network/
  azurerm_subnet/
  azurerm_linux_virtual_machine/
environments/
  dev/
  qa/
  prod/
```

Each environment calls the modules to create a resource group, virtual network, subnet, and Linux VM. The VM module also creates a public IP, network interface, and network security group. SSH (TCP port 22) is allowed only from the CIDR configured as `ssh_source_address_prefix`.

## Environment configuration

Each environment has its own `terraform.tfvars` with its resource names, location, VM size, network ranges, admin username and SSH source CIDR. QA and prod have separate VNet ranges to avoid overlap.

Set a unique, strong `admin_password` for each environment before applying. Do not commit real passwords or other credentials in `.tfvars` files. Update `ssh_source_address_prefix` if your public IP changes; keep it restricted to your IP using `/32`.

The VM size is currently `Standard_B1s` in all environments. Azure charges may apply to VMs and public IPs; check current pricing and your subscription's free-tier eligibility.

## Remote state

The environments use an Azure Storage backend in resource group `rg-devopsinsiders`, storage account `distore758432`, and state key `terraform.tfstate`:

| Environment | Container |
| --- | --- |
| dev | `dev-tfstate` |
| qa | `qa-tfstate` |
| prod | `prod-tfstate` |

Create these containers before initializing Terraform. Authenticate to Azure and ensure your identity can access the storage account and deploy resources. Set `ARM_SUBSCRIPTION_ID` to the target subscription ID.

## Deploy an environment

Run these commands from the repository root, replacing `dev` with `qa` or `prod` as needed:

```powershell
az login
$env:ARM_SUBSCRIPTION_ID = "<subscription-id>"
Set-Location environments\dev
terraform init
terraform plan
terraform apply
```

To remove an environment, run `terraform destroy` from that environment's directory and confirm the plan carefully.

## Azure DevOps pipeline

`azure-pipelines.yml` is manually triggered and asks you to select `dev`, `qa`, or `prod`. The Run Pipeline form also has checkboxes for Checkov, KICS, Trivy, and TFLint (enabled by default); any or all tools can be disabled. Its stages run in order: IaC security and lint, Terraform init, Terraform plan, then Terraform apply with a manual approval job. Terraform commands use the Azure DevOps Terraform extension. Trivy includes tfsec's maintained IaC scanning functionality; tfsec is no longer maintained as a separate tool.

The pipeline uses the Azure Resource Manager service connection `VistaraTechnologies/NextOps`. Install the Terraform extension in your Azure DevOps organization. The service connection identity needs permission to deploy the resources and the `Storage Blob Data Contributor` role on the state storage account/container. The plan is passed to the apply stage as a pipeline artifact; restrict pipeline/artifact access because plan files can contain sensitive values. Azure DevOps stages use separate agents, so Terraform is initialized again in the plan and apply stages.

This repository currently contains Terraform only, so Kubescape (Kubernetes manifest scanning) is not included. The commercial Prisma Cloud and Snyk scanners are also omitted; the pipeline uses the requested open-source tools.

The pipeline scans Terraform configuration in `modules/` and the selected environment. Replace the QA/prod password placeholders and keep real passwords out of source control before running it.