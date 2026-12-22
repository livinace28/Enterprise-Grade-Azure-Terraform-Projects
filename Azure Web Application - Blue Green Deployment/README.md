# Azure Blue-Green Web Application with Terraform

## 1. Project Overview

This project demonstrates the deployment of a cloud-based file management application on Microsoft Azure using **Terraform and ASP.NET Core (.NET 10)**.

The solution uses a modular Terraform architecture to provision the required Azure infrastructure and deploys an ASP.NET Core Razor Pages application to Azure App Service on Linux.

The application integrates with Azure Blob Storage to provide file upload and storage functionality. Azure App Service deployment slots support a blue-green deployment approach, allowing a new application version to be deployed and validated in a staging environment before promoting it to production.

### Key objectives

- Provision Azure infrastructure using reusable Terraform modules.
- Host an ASP.NET Core .NET 10 application on Azure App Service for Linux.
- Implement blue-green deployment using App Service deployment slots.
- Integrate the application with Azure Blob Storage.
- Support uploading and viewing files stored in a Blob Storage container.
- Organize infrastructure configuration by environment.
- Keep application deployment and infrastructure provisioning independently manageable.

---

## 2. Solution Architecture

The solution consists of three primary layers:

### Infrastructure layer
Terraform provisions and manages the Azure resources required by the application.

### Application layer
An ASP.NET Core Razor Pages application provides the user interface and file management functionality.

### Storage layer
Azure Blob Storage provides persistent storage for files uploaded through the application.

### High-level architecture

```text
                    User / Browser
                          |
                          v
                Azure App Service
                 Linux Web App
                          |
              +-----------+-----------+
              |                       |
              v                       v
         Production Slot         Staging Slot
              |                       |
              +-----------+-----------+
                          |
                          v
                ASP.NET Core Application
                       (.NET 10)
                          |
                          v
                  Blob Storage Service
                          |
                          v
                 Azure Blob Storage
                    app-files
```

Terraform manages the infrastructure resources and their dependencies. Application packages are built and deployed separately.

---

## 3. Technology Stack

| Component | Technology |
|---|---|
| Cloud platform | Microsoft Azure |
| Infrastructure as Code | Terraform |
| Infrastructure provider | AzureRM |
| Application framework | ASP.NET Core |
| Application runtime | .NET 10 |
| Application UI | Razor Pages |
| Application hosting | Azure App Service on Linux |
| Deployment strategy | Blue-Green Deployment |
| Deployment slots | Production and Staging |
| Object storage | Azure Blob Storage |
| Application language | C# |
| Command-line tools | Azure CLI, PowerShell |
| Build and packaging | .NET CLI, ZIP deployment |

---

## 4. Azure Resources

The Terraform configuration provisions the following infrastructure components.

| Resource | Purpose |
|---|---|
| Resource Group | Logical grouping of project resources |
| Virtual Network | Network foundation for the application environment |
| Subnet | Network segmentation and application integration |
| App Service Plan | Hosting capacity for the Linux web application |
| Linux Web App | Hosts the ASP.NET Core application |
| Deployment Slot | Provides a staging environment for application releases |
| Storage Account | Provides Azure Blob Storage |
| Blob Container | Stores application-uploaded files |
| IAM / Role Assignments | Manages the required Azure access permissions |

Resource names and deployment-specific values are maintained in the Terraform environment configuration rather than being treated as universal defaults.

---

## 5. Terraform Architecture

The infrastructure is organized using reusable Terraform modules.

### Repository structure

```text
.
├── app/
│   └── WebApp/
│       ├── Controllers/
│       ├── Models/
│       ├── Pages/
│       ├── Properties/
│       ├── Services/
│       │   └── BlobStorageService.cs
│       ├── wwwroot/
│       ├── Program.cs
│       ├── appsettings.json
│       └── WebApp.csproj
│
├── environments/
│   └── dev/
│       ├── backend.tf
│       ├── main.tf
│       ├── outputs.tf
│       ├── providers.tf
│       ├── terraform.tfvars
│       └── variables.tf
│
├── modules/
│   ├── app_service_plan/
│   ├── iam/
│   ├── networking/
│   ├── resource_group/
│   ├── storage_account/
│   ├── web_app/
│   └── web_app_slot/
│
├── .gitignore
├── README.md
└── notes.txt
```

*Generated Terraform working directories, build outputs, publish folders and deployment packages may also exist locally. They are not part of the source-code structure.*

### Module responsibilities

| Module | Responsibility |
|---|---|
| `resource_group` | Creates the Azure Resource Group |
| `networking` | Creates the virtual network and required subnet resources |
| `app_service_plan` | Creates the Linux App Service Plan |
| `web_app` | Creates the Linux Web App |
| `web_app_slot` | Creates the staging deployment slot |
| `storage_account` | Creates the Storage Account and Blob Container |
| `iam` | Configures the required Azure role assignments |

The `environments/dev` directory acts as the Terraform root module and consumes the reusable modules.

This separation makes it easier to maintain infrastructure components independently and extend the solution to additional environments.

---

## 6. Application Overview

The application is an Azure-based file management portal built using ASP.NET Core Razor Pages and C#.

### Application features

- Web-based file management interface.
- File selection from the user's local device.
- Upload files to Azure Blob Storage.
- Display files available in the configured storage container.
- Show storage account and container information.
- Provide an application interface suitable for deployment in staging and production environments.

### Application components

| Component | Responsibility |
|---|---|
| `Program.cs` | Application startup and service configuration |
| `Pages/` | Razor Pages and application UI |
| `Services/BlobStorageService.cs` | Blob Storage operations |
| `Models/` | Application data models |
| `wwwroot/` | Static files, stylesheets and client-side assets |
| `appsettings.json` | Application configuration |

The Blob Storage integration is separated into a dedicated service to keep storage operations independent of the page-level UI implementation.

---

## 7. Blue-Green Deployment Strategy

The project uses Azure App Service deployment slots to support controlled application releases.

### Deployment environments

- **Production:** The primary application environment exposed to users.
- **Staging:** An independent deployment slot used to deploy and validate application changes before production promotion.

### Deployment workflow

```text
        Application Source Code
                  |
                  v
          .NET Build and Publish
                  |
                  v
           ZIP Package Creation
                  |
                  v
          Deploy to Staging Slot
                  |
                  v
          Validate Staging App
                  |
                  v
          Production Promotion
             (Slot Swap)
                  |
                  v
          Production Application
```

The staging slot allows a release to be checked before it is promoted to production.

A slot swap can be used to promote the validated staging deployment. Production promotion should be performed only after the required validation is successful.

---

## 8. Prerequisites

Install the following tools before working with the project:

| Tool | Purpose |
|---|---|
| Terraform CLI | Infrastructure provisioning |
| Azure CLI | Azure authentication and application deployment |
| .NET SDK 10 | Building and publishing the application |
| PowerShell | Running deployment and administration commands |
| Git | Source-code version control |

You also need:

- An Azure subscription with permission to create the required resources.
- Appropriate permissions to create Azure role assignments where required.
- Access to the configured Terraform state backend.
- Access to the project repository and its environment configuration.

Verify the tools:

```powershell
terraform version
az version
dotnet --list-sdks
git --version
```

Authenticate to Azure:

```powershell
az login
```

Verify the active subscription:

```powershell
az account show
```

Use the appropriate subscription and environment configuration for your deployment.

---

## 9. Terraform Deployment

Run Terraform commands from the environment root directory.

```powershell
cd environments/dev
```

### Format Terraform files

```powershell
terraform fmt --recursive
```

### Initialize Terraform

```powershell
terraform init
```

### Validate configuration

```powershell
terraform validate
```

### Review the execution plan

```powershell
terraform plan
```

### Apply infrastructure changes

```powershell
terraform apply
```

Review the proposed changes before approving the apply operation.

### Review Terraform outputs

```powershell
terraform output
```

The outputs provide information about the provisioned resources without requiring resource details to be hardcoded into deployment commands.

---

## 10. Application Build and Deployment

The application is maintained under `app/WebApp`.

### Navigate to the application directory

```powershell
cd app/WebApp
```

### Build the application

```powershell
dotnet build
```

### Publish the application

```powershell
dotnet publish -c Release -o ./publish
```

### Create the deployment package

```powershell
tar.exe -a -cf .\webapp-deploy.zip -C .\publish *
```

### Inspect the ZIP package

```powershell
tar.exe -tf .\webapp-deploy.zip
```

Confirm that the package contains the published application files, assemblies, configuration and `wwwroot` assets.

### Deploy to the staging slot

```powershell
az webapp deploy `
  --resource-group <RESOURCE_GROUP_NAME> `
  --name <WEB_APP_NAME> `
  --slot stage `
  --src-path .\webapp-deploy.zip `
  --type zip
```

Replace the placeholders with the corresponding values from the target environment.

### Validate the staging application

Open the staging URL and verify:

- The application loads successfully.
- The application interface is displayed correctly.
- File upload functionality works.
- Uploaded files are available in the configured Blob Storage container.
- The application can list the stored files.

After successful validation, the staging deployment can be promoted using the App Service slot swap operation.

---

## 11. Security Considerations

Security is an important part of the infrastructure and application design.

- Do not commit credentials, passwords, access keys, client secrets or connection strings containing secrets.
- Do not commit Terraform state files or local Terraform working directories.
- Keep environment-specific values separate from reusable module definitions.
- Use Azure RBAC to grant only the permissions required by the application and deployment processes.
- Prefer managed identity and Microsoft Entra ID-based authentication for Azure resource access where supported by the application configuration.
- Use HTTPS for application access.
- Restrict access to the Terraform state backend.
- Review role assignments and network access rules before deploying to production.
- Store sensitive configuration in an appropriate secret-management service rather than source control.

**Important:** `terraform.tfvars`, application configuration files and deployment settings must be reviewed before sharing the repository. Ensure they contain no credentials or other sensitive values.

---

## 12. Operational Considerations

### Infrastructure management

Terraform should remain the source of truth for infrastructure resources managed by this project.

Changes to infrastructure should be made through the Terraform configuration and reviewed through an execution plan before applying them.

### Application management

Application changes should be built and published into a deployment package before deployment.

Deploy new releases to staging first, validate them, and promote them to production only after successful checks.

### Troubleshooting

| Issue | Initial checks |
|---|---|
| Terraform initialization failure | Check backend configuration, Azure authentication and provider configuration |
| Terraform permission failure | Check subscription and resource-level permissions |
| Application deployment failure | Inspect ZIP package contents and App Service deployment logs |
| Application startup failure | Review App Service application logs and runtime configuration |
| Blob upload failure | Check storage configuration, authentication and required RBAC permissions |
| Files not appearing | Verify the configured storage account, container and listing operation |
| Staging application unavailable | Check slot deployment status and application startup logs |

---

## 13. Repository Hygiene

The following items should not be committed to source control:

- `.terraform/`
- `terraform.tfstate`
- `terraform.tfstate.backup`
- `*.tfplan`
- Application `bin/` and `obj/` directories
- Generated `publish/` directories
- Local deployment ZIP packages
- Credentials, secrets and sensitive configuration

Keep `.terraform.lock.hcl` under version control to preserve the selected Terraform provider dependency versions.

---

## 14. Project Outcome

This project brings together infrastructure automation, application hosting, cloud storage and release management in one practical Azure solution.

It demonstrates:

1. Modular infrastructure provisioning using Terraform.
2. Separation of reusable infrastructure modules and environment configuration.
3. Deployment of a .NET 10 application to Azure App Service on Linux.
4. Integration of an ASP.NET Core application with Azure Blob Storage.
5. Use of Azure App Service deployment slots for blue-green releases.
6. Infrastructure and application deployment workflows that can be maintained independently.

The architecture provides a foundation that can be extended with automated CI/CD pipelines, additional environments, enhanced monitoring and further production-readiness controls as future requirements evolve.

---

## 15. Disclaimer

This repository is intended for learning, demonstration and practical implementation of Azure infrastructure and application deployment concepts.

Resource availability, pricing, regional support, security requirements and service limits depend on the Azure subscription and deployment environment. Review the relevant Azure configuration before applying infrastructure changes.