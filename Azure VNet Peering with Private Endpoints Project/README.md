# Azure VNet Peering with Private Endpoints – Terraform

## 1. Project Overview

This project demonstrates how to provision an Azure network architecture using **modular Terraform**.

It creates two Azure Virtual Networks connected through bidirectional VNet Peering. Two Linux Virtual Machines deployed in the workload VNet access Azure Storage and an Azure Linux Web App hosted in the application VNet through Private Endpoints.

Private DNS Zones provide private name resolution across both VNets.

The infrastructure is provisioned using reusable Terraform modules and a dedicated development environment configuration.

### Key objectives

- Create two Azure Virtual Networks.
- Establish bidirectional VNet Peering.
- Deploy two Linux Virtual Machines without public IP addresses.
- Deploy an Azure Storage Account.
- Configure a Blob Storage Private Endpoint.
- Deploy an Azure Linux Web App.
- Configure a Web App Private Endpoint.
- Configure App Service VNet Integration.
- Create and link Private DNS Zones to both VNets.
- Implement reusable Terraform modules.

## 2. Architecture

### Network topology

| Component | Configuration |
|---|---|
| Resource Group | `rg-vnet-peering-dev` |
| Location | Central India |
| VNet 1 | `vnet-workload-dev` |
| VNet 1 Address Space | `10.10.0.0/16` |
| VNet 2 | `vnet-application-dev` |
| VNet 2 Address Space | `10.20.0.0/16` |
| VM Subnet | `10.10.1.0/24` |
| App Integration Subnet | `10.20.1.0/26` |
| Private Endpoint Subnet | `10.20.2.0/24` |

### VNet 1 – Workload VNet

Contains:
- Linux VM 01 – `vm-workload-dev-01`
- Linux VM 02 – `vm-workload-dev-02`
- VM Network Interfaces
- Network Security Group

### VNet 2 – Application VNet

Contains:
- Storage Account Private Endpoint
- Web App Private Endpoint
- App Service VNet Integration subnet

### Connectivity

Bidirectional VNet Peering connects the two VNets.

The Linux VMs in VNet 1 can use private network connectivity to access the Storage Account and Web App through their respective Private Endpoints in VNet 2, subject to DNS, routing and network security configuration.

## 3. Azure Services Used

| Azure Service | Purpose |
|---|---|
| Azure Resource Group | Infrastructure resource grouping |
| Azure Virtual Network | Private network isolation |
| Azure Subnet | Network segmentation |
| Network Security Group | Network traffic filtering |
| Azure Linux Virtual Machine | Workload hosting |
| Network Interface | VM network connectivity |
| VNet Peering | Private connectivity between VNets |
| Azure Storage Account | Storage service |
| Azure Private Endpoint | Private access to Azure services |
| Azure Private DNS Zone | Private DNS name resolution |
| Azure Private DNS VNet Link | DNS zone association with VNets |
| Azure App Service Plan | Web App hosting infrastructure |
| Azure Linux Web App | Application hosting |
| App Service VNet Integration | Outbound connectivity from Web App into a VNet |

## 4. Terraform Project Structure

```text
project/
│
├── environments/
│   └── dev/
│       ├── versions.tf
│       ├── providers.tf
│       ├── variables.tf
│       ├── terraform.tfvars
│       ├── main.tf
│       └── outputs.tf
│
├── modules/
│   ├── resource-group/
│   ├── virtual-network/
│   ├── subnet/
│   ├── network-security-group/
│   ├── virtual-machine/
│   ├── vnet-peering/
│   ├── storage-account/
│   ├── private-endpoint/
│   ├── private-dns/
│   ├── app-service-plan/
│   ├── web-app/
│   └── vnet-integration/
│
└── README.md
```

### Module responsibilities

| Module | Responsibility |
|---|---|
| `resource-group` | Creates the Azure Resource Group |
| `virtual-network` | Creates Virtual Networks |
| `subnet` | Creates and configures subnets |
| `network-security-group` | Creates the NSG and security rules |
| `virtual-machine` | Creates Linux VMs and Network Interfaces |
| `vnet-peering` | Establishes bidirectional VNet Peering |
| `storage-account` | Creates the Storage Account |
| `private-endpoint` | Creates Private Endpoints |
| `private-dns` | Creates Private DNS Zones and VNet Links |
| `app-service-plan` | Creates the Linux App Service Plan |
| `web-app` | Creates the Linux Web App |
| `vnet-integration` | Configures Web App VNet Integration |

## 5. Network Configuration

### VNet Peering

Two peering connections are configured:

1. `peer-workload-to-application`
2. `peer-application-to-workload`

Both connections allow virtual network access.

VNet Peering provides private network connectivity between the two VNets. It does not automatically establish Private DNS resolution.

### Subnet Configuration

| Subnet | VNet | Address Prefix | Purpose |
|---|---|---|---|
| `snet-vm-dev` | Workload | `10.10.1.0/24` | Linux Virtual Machines |
| `snet-app-integration-dev` | Application | `10.20.1.0/26` | App Service VNet Integration |
| `snet-private-endpoint-dev` | Application | `10.20.2.0/24` | Private Endpoints |

The App Service Integration subnet is delegated to:

`Microsoft.Web/serverFarms`

The Private Endpoint subnet has Private Endpoint network policies disabled in this configuration.

## 6. Private Endpoint and Private DNS Configuration

Private Endpoints provide private IP addresses for accessing supported Azure services through a VNet.

This project configures two Private Endpoints.

### Storage Account Private Endpoint

- Target service: Azure Storage Account
- Subresource: `blob`
- DNS Zone: `privatelink.blob.core.windows.net`
- VNet: Application VNet
- Subnet: `snet-private-endpoint-dev`

### Web App Private Endpoint

- Target service: Azure Linux Web App
- Subresource: `sites`
- DNS Zone: `privatelink.azurewebsites.net`
- VNet: Application VNet
- Subnet: `snet-private-endpoint-dev`

### Private DNS Zones

Two Private DNS Zones are created:

| Private DNS Zone | Purpose |
|---|---|
| `privatelink.blob.core.windows.net` | Blob Storage private name resolution |
| `privatelink.azurewebsites.net` | Web App private name resolution |

Each Private DNS Zone is linked to both VNets.

This allows resources in either VNet to resolve the corresponding private DNS records using Azure-provided DNS.

### Private DNS VNet Links

Four VNet Links are created:

| DNS Zone | Linked VNet |
|---|---|
| Blob Storage DNS Zone | Workload VNet |
| Blob Storage DNS Zone | Application VNet |
| Web App DNS Zone | Workload VNet |
| Web App DNS Zone | Application VNet |

### Private DNS Zone Groups

Each Private Endpoint is associated with its corresponding Private DNS Zone through a Private DNS Zone Group.

This allows Azure to manage the relevant Private Endpoint DNS records.

### Important networking distinction

| Feature | Function |
|---|---|
| VNet Peering | Provides network connectivity between VNets |
| Private DNS Zone | Stores private DNS records |
| Private DNS VNet Link | Makes the DNS zone available to a VNet |
| Private DNS Zone Group | Associates a Private Endpoint with a DNS Zone |
| Private Endpoint | Provides a private IP entry point to an Azure service |

## 7. Azure Storage Account

The project provisions a Storage Account with the following configuration:

| Setting | Value |
|---|---|
| Account Kind | StorageV2 |
| Performance Tier | Standard |
| Replication | LRS |
| Minimum TLS | TLS 1.2 |
| HTTPS Traffic Only | Enabled |
| Public Network Access | Disabled |
| Nested Items Public Access | Disabled |

The Blob Storage Private Endpoint provides the private connectivity path.

A Blob Container is not included in the current implementation.

## 8. Azure Linux Web App

The project creates a Linux Web App with a dedicated Linux App Service Plan.

| Setting | Configuration |
|---|---|
| Operating System | Linux |
| App Service Plan SKU | S1 |
| Python Runtime | 3.12 |
| HTTPS Only | Enabled |
| Minimum TLS | 1.2 |
| FTPS | Disabled |
| Always On | Enabled |
| Public Network Access | Disabled |

### Web App Networking

Two separate networking features are configured:

**Private Endpoint – Inbound connectivity**

Provides private access to the Web App from the connected private network.

**VNet Integration – Outbound connectivity**

Allows the Web App to make outbound connections into the integrated VNet.

These features serve different purposes and are not interchangeable.

## 9. Virtual Machine Configuration

Two Linux Virtual Machines are provisioned in the workload VNet.

| Setting | Configuration |
|---|---|
| Operating System | Ubuntu Linux 22.04 |
| VM Size | Standard_B2s |
| Authentication | SSH Public Key |
| Admin Username | `azureadmin` |
| OS Disk | 30 GB |
| Disk Type | Standard_LRS |
| Public IP | Not configured |

SSH key authentication is used instead of password authentication.

The VMs do not have public IP addresses. Private management access requires an appropriate private connectivity path, such as VPN or ExpressRoute, or another approved management solution.

## 10. Prerequisites

Install the following tools before deploying the infrastructure:

- Terraform CLI 1.6.0 or later.
- Azure CLI.
- An Azure subscription.
- Git.
- An SSH key pair.
- An Azure Storage Account for Terraform remote state.

### Azure Authentication

Authenticate using Azure CLI:

```bash
az login
```

Check the active subscription:

```bash
az account show
```

Set the intended subscription if required:

```bash
az account set --subscription "<SUBSCRIPTION_ID>"
```

### SSH Key Generation

Generate an SSH key pair if one does not already exist:

```bash
ssh-keygen -t ed25519 -f "$HOME/.ssh/azure_vm"
```

The public key is:

```text
~/.ssh/azure_vm.pub
```

The Terraform configuration reads the public key from the path configured in `terraform.tfvars`.

Never commit the private SSH key to source control.

## 11. Terraform Backend Configuration

The project uses the AzureRM backend for remote Terraform state.

Configured backend:

| Setting | Value |
|---|---|
| Backend | AzureRM |
| Resource Group | `newxxxxxxx` |
| Storage Account | `xxxxxxx` |
| Container | `tfstate` |
| State File | `dev.terraform.tfstate` |
| Authentication | Azure CLI |

The backend Resource Group, Storage Account and Blob Container must exist before Terraform initialization.

The backend stores Terraform state separately from the infrastructure being managed.

Do not manually modify the Terraform state file.

## 12. Environment Configuration

The development environment is configured through:

`environments/dev/terraform.tfvars`

Before deployment, update:

- `subscription_id`
- `storage_account_name`
- `web_app_name`

Storage Account names and Web App names must be globally unique.

Also verify that the SSH public key path is correct.

Do not commit credentials, private keys, or sensitive values to Git.

## 13. Terraform Deployment

Run all commands from:

```text
environments/dev
```

### Step 1 – Format Terraform Files

```bash
terraform fmt -recursive
```

### Step 2 – Initialize Terraform

```bash
terraform init
```

### Step 3 – Validate Configuration

```bash
terraform validate
```

Expected result:

```text
Success! The configuration is valid.
```

### Step 4 – Review Execution Plan

```bash
terraform plan
```

Alternatively, save the plan:

```bash
terraform plan -out=tfplan
```

Review all proposed additions, modifications and deletions before proceeding.

### Step 5 – Apply Infrastructure

After reviewing and approving the plan:

```bash
terraform apply tfplan
```

If you did not save a plan file:

```bash
terraform apply
```

### Step 6 – View Terraform Outputs

```bash
terraform output
```

Display VM private IP addresses:

```bash
terraform output vm_private_ips
```

Display the Storage Account name:

```bash
terraform output storage_account_name
```

Display the Web App hostname:

```bash
terraform output web_app_default_hostname
```

## 14. Post-Deployment Validation

After successful deployment, verify the infrastructure in the Azure Portal or through Azure CLI.

### Resource Group

Confirm all resources are deployed in:

`rg-vnet-peering-dev`

### Virtual Networks

Verify:

- Both VNets exist.
- Address spaces are correct.
- All three subnets are configured correctly.
- The App Service Integration subnet has the correct delegation.

### VNet Peering

Verify both peering connections show:

`Connected`

### Virtual Machines

Verify:

- Both Linux VMs are running.
- Both VMs have private IP addresses.
- Neither VM has a public IP address.

### Storage Account

Verify:

- Storage Account exists.
- Public network access is disabled.
- Blob Private Endpoint is approved and connected.

### Web App

Verify:

- Linux Web App is running.
- Public network access is disabled.
- Web App Private Endpoint is approved and connected.
- VNet Integration is configured.

### Private DNS

Verify:

- Both Private DNS Zones exist.
- Each zone has two VNet Links.
- Both Private Endpoints are associated with their respective DNS Zone Groups.
- Appropriate DNS records have been created.

### Connectivity Testing

From a VM with appropriate network access, test DNS resolution:

```bash
nslookup <storage-account-name>.blob.core.windows.net
```

```bash
nslookup <web-app-name>.azurewebsites.net
```

The resolved addresses should correspond to the respective Private Endpoint IP addresses.

For an end-to-end connection test, verify the relevant network routes, NSG rules, service configuration and endpoint approval status as well.

A successful DNS lookup alone does not prove that the service connection is working.

## 15. Important Considerations

- VNet Peering does not automatically configure DNS resolution.
- Private DNS VNet Links and Private DNS Zone Groups have different responsibilities.
- Private Endpoint connectivity and App Service VNet Integration are separate features.
- Private Endpoints do not automatically provide a private management path to Linux VMs.
- Disabling public network access requires an appropriate private access path.
- The current implementation does not include Azure Bastion, VPN Gateway, NAT Gateway, Load Balancer or VM Scale Sets.
- The Storage Account does not currently include a Blob Container.
- The current NSG rules use Azure's default security rules unless additional rules are supplied.
- Confirm regional SKU and runtime availability before deployment.
- Review Azure resource costs before applying the configuration.

## 16. Terraform Cleanup

When the learning exercise is complete, infrastructure can be removed using:

```bash
terraform destroy
```

Review the destruction plan carefully before confirming.

This command deletes the Azure infrastructure managed by this Terraform configuration.

The remote Terraform backend resources are separate and are not managed by this project.

Keep the Terraform state until infrastructure destruction has been verified.

## 17. Learning Outcomes

By completing this project, the following concepts are covered:

1. Reusable Terraform module design.
2. Terraform module inputs and outputs.
3. Terraform `for_each` for multiple resource instances.
4. Azure Virtual Network and subnet architecture.
5. Bidirectional VNet Peering.
6. Network Security Groups and subnet association.
7. Linux VM provisioning with SSH authentication.
8. Azure Storage Private Endpoints.
9. Azure App Service Private Endpoints.
10. Private DNS Zones and VNet Links.
11. Private DNS Zone Groups.
12. App Service VNet Integration.
13. AzureRM remote state management.
14. Terraform formatting, initialization, validation, planning and deployment.

---

**Project:** Azure VNet Peering with Private Endpoints

**Implementation:** Modular Terraform

**Environment:** Development

**Cloud Provider:** Microsoft Azure

**Terraform Provider:** AzureRM `~> 4.8.0`

**Region:** Central India