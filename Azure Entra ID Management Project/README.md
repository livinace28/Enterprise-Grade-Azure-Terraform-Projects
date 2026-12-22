# Terraform Entra ID Management

## 1. Project Overview

This project demonstrates modular Infrastructure as Code (IaC) for managing Microsoft Entra ID resources using Terraform.

The solution follows a reusable, module-based architecture to automate identity administration, including user provisioning, group management, application registrations, service principals, application role assignments, and user lifecycle management.

The project is developed as part of Piyush's independent Terraform learning track.

**The scope is limited to Microsoft Entra ID administration.** It does not provision Azure infrastructure resources such as virtual machines, virtual networks, or storage accounts. Azure Storage is used only as the remote Terraform state backend.

## 2. Objectives

- Implement reusable Terraform modules for Entra ID administration.
- Automate user provisioning through CSV input.
- Manage user profile attributes independently from user provisioning logic.
- Create and manage security groups and group memberships.
- Automate Microsoft Entra ID application registrations.
- Create service principals for registered applications.
- Configure application role assignments between service principals.
- Implement user onboarding and offboarding status management.
- Maintain remote Terraform state using Azure Storage.
- Follow a modular architecture with clear separation of responsibilities.

## 3. Architecture

The project uses a modular Terraform architecture.

```text
Terraform_Entra_ID_Management
│
├── Environment Configuration (dev)
│
├── User Administration
│   ├── CSV User Provisioning
│   ├── User Attributes
│   ├── Lifecycle Management
│   └── Users
│
├── Group Administration
│   ├── Group-Based Administration
│   ├── Groups
│   └── Group Membership
│
└── Application Administration
    ├── Applications
    ├── Service Principals
    └── App Role Assignments
```

### User Management Flow

```text
users.csv
    |
    v
CSV User Provisioning (Module 2)
    |
    v
User Attributes (Module 5)
    |
    v
Lifecycle Management (Module 10)
    |
    v
Users (Module 1)
    |
    v
Microsoft Entra ID
```

### Group Management Flow

```text
groups.csv
    |
    v
Group-Based Administration (Module 6)
    |
    v
Groups (Module 3)
    |
    v
Microsoft Entra ID

Group Membership (Module 4)
    |
    v
Users + Groups
```

### Application Management Flow

```text
Applications (Module 7)
    |
    v
Service Principals (Module 8)
    |
    v
App Role Assignments (Module 9)
    |
    v
Microsoft Entra ID
```

## 4. Technology Stack

| Technology | Purpose |
|---|---|
| Terraform | Infrastructure as Code |
| Microsoft Entra ID | Identity and access management |
| AzureAD Terraform Provider | Entra ID resource management |
| Azure Storage Account | Remote Terraform state |
| Azure CLI | Authentication |
| CSV | Input-driven user and group administration |
| Git | Source control |

### Provider Configuration

The project uses the HashiCorp AzureAD provider.

- Provider: `hashicorp/azuread`
- Version constraint: `~> 3.10.0`
- Minimum Terraform version: `1.6.0`

The AzureRM backend is used exclusively for remote state storage. The AzureRM resource provider is not used to provision Azure infrastructure.

## 5. Project Directory Structure

```text
Terraform_Entra_ID_Management/
│
├── environments/
│   └── dev/
│       ├── main.tf
│       ├── providers.tf
│       ├── variables.tf
│       ├── terraform.tfvars
│       ├── outputs.tf
│       └── versions.tf
│
├── modules/
│   ├── users/
│   ├── csv-user-provisioning/
│   ├── groups/
│   ├── group-membership/
│   ├── user-attributes/
│   ├── group-based-administration/
│   ├── applications/
│   ├── service-principals/
│   ├── app-role-assignments/
│   └── lifecycle-management/
│
├── data/
│   ├── users.csv
│   ├── groups.csv
│   ├── group-membership.csv
│   └── user-attributes.csv
│
├── .gitignore
├── .terraform.lock.hcl
└── README.md
```

Each module contains:

- `main.tf` — resource definitions and module logic.
- `variables.tf` — module input variables.
- `outputs.tf` — module outputs.

## 6. Module Description

| Module | Responsibility |
|---|---|
| 1. Users | Creates and manages Microsoft Entra ID users. |
| 2. CSV User Provisioning | Reads user information from CSV and prepares user configurations. |
| 3. Groups | Creates and manages Entra ID security groups. |
| 4. Group Membership | Manages user membership in security groups. |
| 5. User Attributes | Enriches user configurations with department, job title, and usage location. |
| 6. Group-Based Administration | Reads group definitions from CSV and prepares group configurations. |
| 7. Applications | Creates application registrations and custom application roles. |
| 8. Service Principals | Creates enterprise application identities for application registrations. |
| 9. App Role Assignments | Assigns application roles between client and resource service principals. |
| 10. Lifecycle Management | Controls user account lifecycle status, including active and disabled states. |

### Important Design Decisions

**Single ownership of Entra ID users**

The Users module is the only module that manages the actual `azuread_user` resource.

The User Attributes and Lifecycle Management modules prepare and enrich user configurations. They do not create duplicate user resources.

**CSV-driven administration**

CSV files provide input for bulk user provisioning and group administration. This separates input data from reusable Terraform resource definitions.

**Application and service principal separation**

An application registration represents the application definition, while its service principal represents its identity in the Entra ID tenant.

The project manages these as separate resources.

**Lifecycle management**

The lifecycle module passes the desired account status to the Users module:

- `active` — enables the user account.
- `disabled` — disables the user account.

Disabling an account does not automatically revoke existing sessions, remove group memberships, or remove assigned licenses.

## 7. Microsoft Entra ID Resources Managed

The project manages the following resource types:

| Resource | Terraform resource |
|---|---|
| Users | `azuread_user` |
| Security Groups | `azuread_group` |
| Group Memberships | `azuread_group_member` |
| Application Registrations | `azuread_application` |
| Service Principals | `azuread_service_principal` |
| Application Role Assignments | `azuread_app_role_assignment` |

## 8. Authentication and Permissions

### Authentication

Azure CLI authentication is used for the AzureAD provider.

Log in using:

```bash
az login --allow-no-subscriptions
```

Provider configuration:

```hcl
provider "azuread" {
  use_cli = true
}
```

### Required Permissions

The executing identity must have sufficient Microsoft Entra ID permissions to perform the operations managed by Terraform.

Examples include:

- Create and manage users.
- Create and manage groups.
- Manage group memberships.
- Create application registrations.
- Create service principals.
- Assign application roles.

The precise permissions depend on the operation and tenant configuration.

The identity also needs appropriate Azure Storage data-plane permissions to access the remote Terraform state container.

**Note:** Azure subscription Contributor permissions alone do not automatically provide Microsoft Entra ID directory permissions or Azure Storage Blob data access.

## 9. Remote State Management

Terraform state is stored remotely in an Azure Storage Account.

### Backend Configuration

| Setting | Value |
|---|---|
| Resource Group | `newxxxxxx` |
| Storage Account | `demostrxxxxx` |
| Container | `tfstate` |
| State File | `entra-id-dev.tfstate` |
| Backend | AzureRM |
| Authentication | Azure CLI / Microsoft Entra ID |

Backend configuration:

```hcl
backend "azurerm" {
  resource_group_name  = "newxxxxxx"
  storage_account_name = "demostrxxxxx"
  container_name       = "tfstate"
  key                  = "entra-id-dev.tfstate"

  use_cli           = true
  use_azuread_auth  = true
}
```

### Why Remote State?

- Maintains a centralized Terraform state file.
- Allows the project to be resumed across local sessions.
- Avoids relying exclusively on local state files.
- Supports state locking through the Azure Storage backend.
- Separates Terraform state storage from Entra ID resource management.

Terraform state can contain sensitive information, including initial user passwords. Access to the storage account and state container must therefore be restricted.

## 10. Deployment Instructions

### Prerequisites

Install and configure:

1. Terraform 1.6.0 or later.
2. Azure CLI.
3. Access to a Microsoft Entra ID tenant.
4. Appropriate Entra ID directory permissions.
5. Azure Storage access for the remote state backend.
6. Git (optional, for source control).

### Step 1 — Clone or Download the Project

Navigate to the project directory:

```bash
cd D:/Study/
```

### Step 2 — Authenticate

```bash
az login --allow-no-subscriptions
```

### Step 3 — Navigate to the Development Environment

```bash
cd environments/dev
```

### Step 4 — Initialize Terraform

```bash
terraform init
```

This initializes the AzureAD provider and configures the remote Azure Storage backend.

### Step 5 — Format Terraform Files

```bash
terraform fmt -recursive
```

### Step 6 — Validate the Configuration

```bash
terraform validate
```

### Step 7 — Review the Execution Plan

```bash
terraform plan
```

Review the proposed changes carefully before proceeding.

### Step 8 — Apply the Configuration

```bash
terraform apply
```

Review the plan and enter `yes` when prompted.

### Step 9 — View Outputs

```bash
terraform output
```

To view user lifecycle information:

```bash
terraform output lifecycle_managed_users
```

## 11. CSV Input Files

The project uses CSV files to separate administrative input data from Terraform module implementation.

### users.csv

Contains user identity information and temporary initial passwords.

```csv
user_key,user_principal_name,display_name,mail_nickname,given_name,surname,initial_password
```

### groups.csv

Contains security group definitions.

```csv
group_key,display_name,description,security_enabled,mail_enabled,mail_nickname
```

### group-membership.csv

Defines the relationship between users and groups.

```csv
membership_key,user_key,group_key
```

### user-attributes.csv

Contains additional user profile attributes.

```csv
user_key,department,job_title,usage_location
```

The CSV files must use the expected headers and logical keys referenced by the Terraform configuration.

## 12. Security Considerations

- Never commit passwords or other sensitive credentials to source control.
- Keep user CSV files containing temporary passwords out of Git.
- Restrict access to the remote Terraform state container.
- Avoid exposing sensitive values through Terraform outputs.
- Review Terraform plans before applying changes.
- Use appropriate least-privilege directory permissions.
- Protect the Terraform state file because it may contain sensitive user information.
- Use temporary initial passwords for test user provisioning and require users to change them at first sign-in.

The `.gitignore` file should exclude sensitive input files and local Terraform working files.

## 13. Important Operational Considerations

- Terraform should remain the source of truth for resources it manages.
- Avoid manually deleting Terraform-managed Entra ID resources through the portal.
- Use Terraform configuration changes to manage resource lifecycle.
- Changes to CSV input can result in changes to managed resources.
- A Terraform plan must be reviewed before every apply.
- Disabling a user account is not equivalent to complete offboarding.
- Existing group memberships and licenses are not automatically removed by the lifecycle module.
- Application role assignments and directory permissions are separate concepts.

## 14. Verification

The deployment can be verified through the Microsoft Entra admin center.

| Terraform Module | Portal Verification |
|---|---|
| Users | Identity → Users → All users |
| Groups | Identity → Groups → All groups |
| Group Membership | Open a group → Members |
| Applications | Identity → Applications → App registrations |
| Service Principals | Identity → Applications → Enterprise applications |
| App Role Assignments | Enterprise applications → Resource application → Users and groups |
| Lifecycle Management | Identity → Users → Select user → Properties |

The application role assignment can be verified by checking that the client service principal has the expected application role on the resource enterprise application.

## 15. Project Status

All ten planned modules have been implemented, integrated, applied, and verified during development.

| # | Module | Status |
|---:|---|---|
| 1 | Users | Complete |
| 2 | CSV User Provisioning | Complete |
| 3 | Groups | Complete |
| 4 | Group Membership | Complete |
| 5 | User Attributes | Complete |
| 6 | Group-Based Administration | Complete |
| 7 | Applications | Complete |
| 8 | Service Principals | Complete |
| 9 | App Role Assignments | Complete |
| 10 | Lifecycle Management | Complete |

The initial lifecycle configuration was applied with all three test users remaining enabled. A separate disable-and-reactivate demonstration can be performed as an additional exercise.

## 16. Learning Outcomes

Through this project, the following Terraform and Microsoft Entra ID concepts were practiced:

- Modular Terraform architecture.
- Module input variables and outputs.
- `for_each` for resource creation.
- Complex variable types and object structures.
- Optional attributes and default values.
- Dynamic blocks.
- Local values and `merge()`.
- CSV parsing with `csvdecode()` and `file()`.
- Terraform expressions such as `lookup()`, `try()`, `one()`, and `alltrue()`.
- Module dependency management.
- Microsoft Entra ID users, groups, and application identities.
- Application role assignments.
- Remote state management.
- Terraform formatting, validation, planning, and application.

## 17. Conclusion

This project demonstrates how Terraform modules can be used to build a structured and reusable Microsoft Entra ID administration solution.

By separating user provisioning, profile enrichment, group administration, application management, and lifecycle orchestration into dedicated modules, the solution provides a maintainable foundation for identity administration through Infrastructure as Code.

**Project:** Terraform Entra ID Management  
**Learning Track:** Independent Terraform Course  
**Environment:** Development  
**Scope:** Microsoft Entra ID Administration  
**Implementation:** Modular Terraform