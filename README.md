# Azure AKS Three-Tier Application Platform
### Modular Terraform | Azure Kubernetes Service | ASP.NET Core | Azure SQL | Helm | Prometheus | Grafana

---

## 1. Project Overview

This repository contains an end-to-end implementation of a three-tier Product Management application hosted on Microsoft Azure Kubernetes Service (AKS).

The platform is provisioned using modular Terraform. Application components are containerized with Docker, stored in Azure Container Registry (ACR), and deployed to AKS using Helm.

The application consists of:

1. **Presentation tier:** ASP.NET Core MVC web application.
2. **Application tier:** ASP.NET Core REST API.
3. **Data tier:** Azure SQL Database.

The API communicates with Azure SQL Database through a Private Endpoint. The database is not exposed through its public endpoint.

The platform additionally implements:

- Azure Virtual Network and subnet isolation.
- Azure Kubernetes Service with Azure CNI Overlay.
- Azure Container Registry integration.
- Managed identities and Microsoft Entra Workload Identity.
- Azure Key Vault integration for ASP.NET Core Data Protection.
- Kubernetes Gateway API routing through AKS Application Routing with Istio.
- Azure Files CSI-backed persistent storage for Data Protection keys.
- Prometheus-based Kubernetes monitoring.
- Grafana dashboards.
- Terraform remote state.
- Helm-based application lifecycle management.

The project is designed as a learning and demonstration environment. Some production hardening measures are intentionally outside its current scope; these are documented in the limitations section.

## 2. Project Objectives

The main objectives are:

- Build reusable Terraform modules for Azure infrastructure.
- Provision an AKS cluster using Terraform.
- Integrate AKS with Azure Container Registry.
- Deploy containerized .NET applications.
- Implement communication between the web application and REST API.
- Connect the API to Azure SQL Database through private networking.
- Run database migrations as part of the API deployment.
- Configure Kubernetes Gateway API routing.
- Implement workload authentication to Azure services without application-stored Azure credentials.
- Persist ASP.NET Core Data Protection keys.
- Configure Prometheus and Grafana.
- Validate application functionality, infrastructure health, and monitoring.
- Document deployment, troubleshooting, security considerations, and cleanup.

## 3. Architecture

### 3.1 Logical architecture

```text
                         End Users
                             |
                             |
                        HTTP : 80
                             |
                             v
                 Azure Standard Load Balancer
                             |
                             v
                    AKS Istio Gateway
                             |
                             v
                       HTTPRoute
                             |
                             v
                 Product Web - 2 Replicas
                   ASP.NET Core MVC
                             |
                             |
                       ClusterIP
                             |
                             v
                 Product API - 2 Replicas
                   ASP.NET Core REST API
                             |
                             |
                    Azure SQL Connection
                             |
                             v
                     Azure Private DNS
                             |
                             v
                    SQL Private Endpoint
                             |
                             v
                     Azure SQL Database


              Azure Container Registry
                         |
                         |
                    Image Pull
                         |
                         v
                    AKS Cluster


              AKS Workload Identity
                         |
                         |
                  Federated Identity
                         |
                         v
                 Microsoft Entra ID
                         |
                         v
                   Azure Key Vault
                         |
                         v
              Data Protection Encryption


                 Azure Files CSI
                         |
                         v
                Product Web Key PVC
                         |
                         v
                   /app/keys


                  AKS Cluster Metrics
                         |
                         v
                     Prometheus
                         |
                         v
                      Grafana
```

### 3.2 Application request flow

1. A user opens the public application endpoint.
2. The Azure Load Balancer forwards traffic to the AKS Istio Gateway.
3. The Kubernetes HTTPRoute directs the request to the Product Web service.
4. The Product Web application renders the user interface.
5. Product Web calls Product API through its internal Kubernetes service.
6. Product API performs the requested CRUD operation.
7. Entity Framework Core communicates with Azure SQL Database.
8. SQL traffic travels through the Private Endpoint and private DNS resolution.
9. The API returns the result to Product Web.
10. Product Web renders the response in the browser.

### 3.3 Azure resource inventory

The following resources were deployed for the development environment.

| Resource | Name / Configuration |
|---|---|
| Resource Group | `rg-aks-platform-dev` |
| Region | `centralindia` |
| Virtual Network | `vnet-aks-platform-dev` |
| AKS Cluster | `aks-platform-dev` |
| Container Registry | `acraksplatformdev` |
| ACR Login Server | `acraksplatformdev.azurecr.io` |
| SQL Server | `sql-aks-platform-dev` |
| SQL Database | `sqldb-platform-dev` |
| SQL SKU | S0 |
| Key Vault | `kvaksplatformdev` |
| Product Web User-Assigned Identity | `id-product-web-dev` |
| Product Web Key Vault Key | `product-web-data-protection` |
| Kubernetes Namespace | `product-api` |
| Monitoring Namespace | `monitoring` |
| AKS Kubernetes Version | 1.36 |
| AKS Node VM Size | Standard_D2s_v3 |
| AKS Autoscaling | 1–3 nodes |
| AKS Network Plugin | Azure CNI Overlay |
| AKS Network Policy | Azure |
| AKS Load Balancer | Standard |

The exact subnet names, CIDR allocations, resource IDs, and other module-specific settings are maintained in the Terraform configuration.

### 3.4 Network configuration

The deployed network design includes:

| Network component | Configuration |
|---|---|
| AKS subnet | `10.20.0.0/22` |
| Private Endpoint subnet | `10.20.5.0/24` |
| SQL Private Endpoint | `10.20.5.4` |
| SQL Private DNS Zone | `privatelink.database.windows.net` |
| AKS network mode | Azure CNI Overlay |
| Network policy | Azure |
| Gateway protocol | HTTP |
| Public API endpoint | Enabled for this learning environment |

The AKS subnet and Private Endpoint subnet are separated to keep application infrastructure distinct from private service connectivity.

The SQL Server public network access is disabled. Application connectivity uses the private endpoint.

The AKS Kubernetes API endpoint remains public in this implementation. It is not the same thing as exposing the SQL Server publicly.

---

## 4. Repository Structure

```text
AKS/
│
├── app/
│   │
│   ├── ProductApi/
│   │   ├── Controllers/
│   │   │   └── ProductsController.cs
│   │   ├── Data/
│   │   │   └── AppDbContext.cs
│   │   ├── Migrations/
│   │   │   ├── InitialCreate migration
│   │   │   └── AppDbContextModelSnapshot.cs
│   │   ├── Models/
│   │   │   └── Product.cs
│   │   ├── Dockerfile
│   │   ├── ProductApi.csproj
│   │   ├── Program.cs
│   │   └── appsettings.json
│   │
│   └── ProductWeb/
│       ├── Controllers/
│       │   └── ProductsController.cs
│       ├── Models/
│       ├── Views/
│       │   ├── Products/
│       │   ├── Shared/
│       │   └── Home/
│       ├── wwwroot/
│       ├── Dockerfile
│       ├── ProductWeb.csproj
│       ├── Program.cs
│       └── appsettings.json
│
├── environments/
│   └── dev/
│       ├── backend.tf
│       ├── main.tf
│       ├── outputs.tf
│       ├── providers.tf
│       ├── variables.tf
│       ├── versions.tf
│       ├── terraform.tfvars
│       └── .terraform.lock.hcl
│
├── modules/
│   ├── aks/
│   ├── container-registry/
│   ├── key-vault/
│   ├── managed-identity/
│   ├── networking/
│   ├── private-dns/
│   ├── private-endpoint/
│   ├── resource-group/
│   └── sql-database/
│
├── helm/
│   ├── product-api/
│   │   ├── templates/
│   │   │   ├── configmap.yaml
│   │   │   ├── deployment.yaml
│   │   │   ├── migration-job.yaml
│   │   │   └── service.yaml
│   │   ├── Chart.yaml
│   │   └── values.yaml
│   │
│   └── product-web/
│       ├── templates/
│       │   ├── configmap.yaml
│       │   ├── deployment.yaml
│       │   ├── ingress.yaml
│       │   ├── service.yaml
│       │   └── serviceaccount.yaml
│       ├── Chart.yaml
│       └── values.yaml
│
├── k8s/
│   ├── gateway.yaml
│   ├── product-web-keys-pvc.yaml
│   └── product-web-route.yaml
│
├── monitoring/
│
├── docs/
│   ├── aks-platform.png
│   ├── application-design.png
│   ├── architecture-components.png
│   ├── deployment-workflow.png
│   ├── implementation-decisions.png
│   ├── target-strucure.png
│   └── tech-stack.png
│
├── monitoring-values.yaml
├── .gitignore
└── README.md
```

The `publish` directory under Product API contains generated migration bundle artifacts used by the migration workflow. Build artifacts such as `bin` and `obj` are generated locally.

---

## 5. Prerequisites

Install the following tools on the deployment workstation.

| Tool | Purpose |
|---|---|
| Azure CLI | Authenticate and manage Azure resources |
| Terraform | Provision infrastructure |
| Docker Desktop | Build and push container images |
| .NET 10 SDK | Restore and build applications |
| kubectl | Manage Kubernetes resources |
| Helm | Deploy Kubernetes charts |
| PowerShell 7 or Windows PowerShell | Execute deployment commands |

Verify installations:

```powershell
az version
terraform version
docker version
dotnet --version
kubectl version --client
helm version
```

Authenticate to Azure:

```powershell
az login
```

If multiple subscriptions are available, select the correct subscription:

```powershell
az account list --output table
az account set --subscription "<SUBSCRIPTION_ID>"
az account show --output table
```

The signed-in identity requires appropriate permissions to create and manage the Azure resources in this project.

For the Key Vault key creation step, the identity executing Terraform also requires the necessary Key Vault data-plane permissions. Azure subscription Contributor alone does not automatically provide all Key Vault key operations.

### Terraform backend prerequisite

The project uses an existing remote Terraform state backend.

The backend storage infrastructure is shared and is not created or destroyed by this project.

The configured backend is:

| Setting | Value |
|---|---|
| State resource group | `newExp` |
| Storage account | `demostoragexxx999` |
| Container | `tfstate` |
| State key | `dev.terraform.tfstate` |

Do not delete the shared backend as part of Day 19 cleanup.

---

## 6. Terraform Deployment

### 6.1 Understand the Terraform layout

All environment-specific Terraform execution is performed from:

```text
environments/dev
```

The root Terraform configuration calls reusable modules from the `modules` directory.

The modules are responsible for:

- Resource Group creation.
- VNet, subnets, and NSG configuration.
- AKS cluster provisioning.
- ACR provisioning.
- Azure SQL Server and Database provisioning.
- SQL Private Endpoint configuration.
- Private DNS Zone configuration.
- Managed identity creation.
- Key Vault and cryptographic key configuration.

The configuration uses the AzureRM provider and Azure CLI authentication.

### 6.2 Configure Terraform variables

Review:

```powershell
Get-Content .\environments\dev\variables.tf
Get-Content .\environments\dev\terraform.tfvars
```

Update `terraform.tfvars` with values appropriate for the target subscription and environment.

Typical values include:

- Subscription ID.
- Environment name.
- Azure region.
- Resource naming configuration.
- SQL administrator login.
- SQL administrator password.
- AKS node configuration.
- Network CIDR configuration.

Use the exact variable names declared in `variables.tf`.

**Important:** Never paste passwords into README files, source code, Git commits, terminal screenshots, or support messages.

The current project uses `terraform.tfvars` for learning-environment configuration. The file is excluded from Git.

Terraform state can contain sensitive values, including database credentials. Protect access to the remote state storage account and its container.

### 6.3 Initialize Terraform

From the repository root:

```powershell
Set-Location E:\Study\AKS

Set-Location .\environments\dev

terraform init
```

Terraform initializes the AzureRM provider and connects to the configured remote backend.

### 6.4 Validate the configuration

```powershell
terraform fmt -recursive
terraform validate
```

Review the module configuration and ensure there are no unexpected changes.

### 6.5 Generate and review a plan

```powershell
terraform plan -out=aks.tfplan
```

Review the plan carefully.

Verify:

- The intended resource group and region are correct.
- No unrelated resources are being modified.
- The AKS cluster is not being unnecessarily replaced.
- SQL public access is disabled.
- Private Endpoint and DNS resources are included.
- ACR and AKS identity permissions are configured.
- Key Vault and managed identity resources are present.
- No shared Terraform backend resources are being destroyed.

Apply the saved plan:

```powershell
terraform apply aks.tfplan
```

When applying a saved plan, do not append `--auto-approve`. Terraform applies the saved plan directly.

### 6.6 Verify Terraform outputs

```powershell
terraform output
```

Important outputs include the AKS cluster details, ACR login server, Key Vault URI, Data Protection key identifier, and Product Web managed identity client ID.

Known outputs from this deployment:

```text
data_protection_key_id =
https://kvaksplatformdev.vault.azure.net/keys/product-web-data-protection

key_vault_uri =
https://kvaksplatformdev.vault.azure.net/

product_web_identity_client_id =
21163818-d1bb-4db6-b8bd-f53005017423
```

The versionless Key Vault key identifier allows the application to reference the key without hardcoding a specific key version.

---

## 7. Azure SQL Database Configuration

### 7.1 SQL resources

The deployment includes:

- Azure SQL logical server: `sql-aks-platform-dev`
- Database: `sqldb-platform-dev`
- Database SKU: S0
- Administrator login: `sqladminuser`
- SQL Private Endpoint: `10.20.5.4`
- Private DNS Zone: `privatelink.database.windows.net`

Public network access to the SQL Server is disabled.

The API must connect from the AKS network through the Private Endpoint.

### 7.2 SQL administrator password requirements

Use a strong, unique SQL administrator password.

The password must satisfy Azure SQL password complexity requirements and must not be embedded in:

- Dockerfiles.
- Helm templates.
- Application source code.
- Git-tracked configuration.
- README documentation.
- PowerShell scripts committed to the repository.

For a new deployment, generate a password securely in PowerShell rather than hardcoding it in a script.

Example interactive password entry:

```powershell
$securePassword = Read-Host "Enter the SQL administrator password" -AsSecureString

$credential = New-Object System.Management.Automation.PSCredential(
    "sqladminuser",
    $securePassword
)

$sqlPassword = $credential.GetNetworkCredential().Password
```

Use the resulting `$sqlPassword` only in the current PowerShell session when needed.

This approach avoids placing the password directly in the command history. The password still exists temporarily in process memory as plaintext when it is passed to Terraform or Kubernetes.

For a new environment, ensure the value supplied to Terraform matches the SQL administrator password configured for the SQL Server.

### 7.3 Common PowerShell password and connection-string pitfalls

PowerShell treats characters such as `$`, `;`, `&`, and quotation marks specially in certain contexts.

SQL connection strings also use semicolons as property separators.

Common mistakes include:

- Expanding `$` inside a double-quoted password unexpectedly.
- Splitting a connection string into multiple command-line arguments.
- Passing an incorrectly quoted `--from-literal` argument.
- Printing the complete connection string during troubleshooting.
- Accidentally adding an extra quote or whitespace to the password.
- Using the wrong SQL server hostname.
- Omitting `Encrypt=True` or `TrustServerCertificate=False`.
- Forgetting that the application runs inside Kubernetes and cannot use `localhost` to reach the Azure SQL Server.

Keep the complete connection string in a PowerShell variable and pass it as one argument.

A typical connection string structure is:

```text
Server=tcp:<SQL_SERVER_FQDN>,1433;Initial Catalog=sqldb-platform-dev;Persist Security Info=False;User ID=sqladminuser;Password=<SQL_PASSWORD>;MultipleActiveResultSets=False;Encrypt=True;TrustServerCertificate=False;Connection Timeout=30;
```

Replace the placeholders with the real values. Never commit the populated string.

### 7.4 Verify SQL private connectivity

Inspect the SQL Server:

```powershell
az sql server show `
    --resource-group rg-aks-platform-dev `
    --name sql-aks-platform-dev `
    --output table
```

Inspect the Private Endpoint:

```powershell
az network private-endpoint list `
    --resource-group rg-aks-platform-dev `
    --output table
```

Inspect the Private DNS Zone:

```powershell
az network private-dns zone show `
    --resource-group rg-aks-platform-dev `
    --name privatelink.database.windows.net `
    --output table
```

The SQL hostname must resolve to the private endpoint address from an appropriately connected network.

A workstation outside the VNet should not be expected to resolve the SQL hostname to the private IP unless it has the required private network connectivity and DNS configuration.

### 7.5 Database migrations

The Product API uses Entity Framework Core migrations.

The Helm chart includes a Kubernetes migration Job that executes the Linux migration bundle before the application upgrade proceeds.

This avoids requiring the API application itself to run database schema changes on every replica startup.

The migration bundle must be compatible with the Linux container runtime used by the Job.

The migration Job is configured as a Helm lifecycle hook and is automatically deleted after successful execution.

If a migration fails:

```powershell
kubectl get jobs -n product-api
kubectl get pods -n product-api
kubectl describe jobs -n product-api
```

Inspect the failed Job's pod logs:

```powershell
kubectl get pods -n product-api
kubectl logs <MIGRATION_POD_NAME> -n product-api
```

Check:

- SQL credentials.
- SQL hostname.
- Private DNS resolution.
- Private Endpoint connectivity.
- Database permissions.
- Migration bundle architecture.
- Connection string configuration.

Do not delete or recreate the database to resolve an ordinary migration problem.

---

## 8. Build and Publish Application Images

Both application components are built using Docker and stored in ACR.

### 8.1 Authenticate to ACR

```powershell
az acr login --name acraksplatformdev
```

Verify the registry:

```powershell
az acr show `
    --name acraksplatformdev `
    --resource-group rg-aks-platform-dev `
    --output table
```

### 8.2 Product API

Source directory:

```text
app/ProductApi
```

Build the API image from the repository root:

```powershell
docker build `
    -t product-api:v2 `
    .\app\ProductApi
```

Tag it for ACR:

```powershell
docker tag product-api:v2 acraksplatformdev.azurecr.io/product-api:v2
```

Push the image:

```powershell
docker push acraksplatformdev.azurecr.io/product-api:v2
```

Verify the image tag:

```powershell
az acr repository show-tags `
    --name acraksplatformdev `
    --repository product-api `
    --output table
```

The deployed Product API image was:

```text
acraksplatformdev.azurecr.io/product-api:v2
```

### 8.3 Product Web

Source directory:

```text
app/ProductWeb
```

Restore and build:

```powershell
dotnet restore .\app\ProductWeb\ProductWeb.csproj

dotnet build .\app\ProductWeb\ProductWeb.csproj
```

Build the Docker image:

```powershell
docker build `
    -t product-web:v3 `
    .\app\ProductWeb
```

Authenticate to ACR if necessary:

```powershell
az acr login --name acraksplatformdev
```

Tag the image:

```powershell
docker tag product-web:v3 acraksplatformdev.azurecr.io/product-web:v3
```

Push:

```powershell
docker push acraksplatformdev.azurecr.io/product-web:v3
```

Verify:

```powershell
az acr repository show-tags `
    --name acraksplatformdev `
    --repository product-web `
    --output table
```

The deployed Product Web image was:

```text
acraksplatformdev.azurecr.io/product-web:v3
```

### 8.4 Image-publishing considerations

- Use explicit version tags rather than relying on `latest`.
- Update the Helm values file when publishing a new version.
- Ensure the image repository and tag match the registry.
- Confirm that the AKS identity has permission to pull from ACR.
- Keep Docker build contexts limited to the relevant application directory.
- Do not include passwords, local configuration files, or generated secrets in Docker images.
- Rebuild and republish images when application code or dependencies change.

The AKS managed identity is assigned the `AcrPull` role for the registry.

---

## 9. AKS Configuration

### 9.1 Retrieve AKS credentials

```powershell
az aks get-credentials `
    --resource-group rg-aks-platform-dev `
    --name aks-platform-dev `
    --overwrite-existing
```

Check the current Kubernetes context:

```powershell
kubectl config current-context
```

Check cluster connectivity:

```powershell
kubectl get nodes -o wide
```

Check cluster information:

```powershell
kubectl cluster-info
```

### 9.2 Verify node status

```powershell
kubectl get nodes
```

The deployed cluster autoscaled to three Ready nodes during monitoring installation.

The configured autoscaling range is 1–3 nodes.

The cluster may not remain at three nodes after workload changes or autoscaler decisions. Node count is dynamic.

### 9.3 AKS and ACR integration

The AKS managed identity is granted `AcrPull` permission on the ACR.

This allows Kubernetes to pull private container images without storing ACR administrator credentials in Kubernetes Secrets.

The ACR administrator account is disabled.

### 9.4 Namespace

The application resources are deployed into:

```text
product-api
```

Create the namespace if it does not already exist:

```powershell
kubectl create namespace product-api --dry-run=client -o yaml |
    kubectl apply -f -
```

---

## 10. Kubernetes SQL Secret

The Product API requires a SQL connection string.

The connection string is provided to Kubernetes through a Secret named:

```text
product-api-db
```

The Secret is created separately from the Helm chart so that database credentials are not committed to the repository.

### 10.1 Create the Secret

First prepare the connection string in the current PowerShell session.

Use the actual SQL server FQDN and administrator password:

```powershell
$sqlPasswordSecure = Read-Host "SQL administrator password" -AsSecureString

$sqlPassword = (
    New-Object System.Management.Automation.PSCredential(
        "sqladminuser",
        $sqlPasswordSecure
    )
).GetNetworkCredential().Password

$sqlServer = "<SQL_SERVER_FQDN>"

$connectionString = "Server=tcp:$sqlServer,1433;Initial Catalog=sqldb-platform-dev;Persist Security Info=False;User ID=sqladminuser;Password=$sqlPassword;MultipleActiveResultSets=False;Encrypt=True;TrustServerCertificate=False;Connection Timeout=30;"
```

The following command passes the entire connection string as one argument:

```powershell
kubectl create secret generic product-api-db `
    --namespace product-api `
    --from-literal="ConnectionStrings__DefaultConnection=$connectionString" `
    --dry-run=client `
    -o yaml |
    kubectl apply -f -
```

**Important:** `ConnectionStrings__DefaultConnection` must match the configuration key expected by Product API. Verify the actual key in `appsettings.json`, `Program.cs`, and the Helm deployment before using this procedure for a different version of the application.

The double underscore is the .NET configuration convention for nested configuration keys.

### 10.2 Verify the Secret without exposing its value

```powershell
kubectl get secret product-api-db -n product-api
```

Do not use commands that print the decoded connection string.

Avoid:

```powershell
kubectl get secret product-api-db -n product-api -o yaml
```

when sharing terminal output, because the Secret's data is base64-encoded rather than encrypted by base64 itself.

### 10.3 Update an existing Secret

The same `kubectl create secret ... --dry-run=client -o yaml | kubectl apply -f -` procedure can update the Secret.

After updating it, restart the API deployment if the application reads its environment variables only at startup:

```powershell
kubectl rollout restart deployment/product-api -n product-api

kubectl rollout status deployment/product-api -n product-api
```

### 10.4 Important security considerations

A Kubernetes Secret is not automatically a complete secret-management solution.

- Restrict RBAC access to Secrets.
- Protect the Kubernetes API endpoint.
- Use encrypted secret storage at rest.
- Do not print decoded Secret data.
- Do not store populated connection strings in Git.
- For production, consider integrating Azure Key Vault with an appropriate secret-delivery mechanism and workload-specific access controls.

---

## 11. Deploy Product API with Helm

The Product API Helm chart is located at:

```text
helm/product-api
```

Validate the chart:

```powershell
helm lint .\helm\product-api
```

Render the manifests before installation:

```powershell
helm template product-api .\helm\product-api `
    --namespace product-api
```

Install or upgrade:

```powershell
helm upgrade --install product-api .\helm\product-api `
    --namespace product-api `
    --create-namespace `
    --wait `
    --timeout 10m
```

Inspect the release:

```powershell
helm status product-api -n product-api

helm list -n product-api
```

Inspect Kubernetes resources:

```powershell
kubectl get deployments -n product-api

kubectl get pods -n product-api -o wide

kubectl get services -n product-api

kubectl get jobs -n product-api
```

The API deployment uses two replicas.

The API service is exposed internally using ClusterIP.

The API is not intended to be directly exposed to the public internet.

### API health endpoint

The Product API exposes:

```text
/health
```

For internal verification, use port forwarding:

```powershell
kubectl port-forward svc/product-api -n product-api 8080:80
```

In another PowerShell terminal:

```powershell
Invoke-WebRequest http://localhost:8080/health
```

The exact service port and container port must match the deployed Helm chart.

---

## 12. Persistent Storage for Product Web

ASP.NET Core Data Protection requires persistent key storage when multiple replicas must share the same key ring.

The project uses Azure Files CSI-backed persistent storage.

The Kubernetes manifest is:

```text
k8s/product-web-keys-pvc.yaml
```

Apply it:

```powershell
kubectl apply -f .\k8s\product-web-keys-pvc.yaml
```

Verify:

```powershell
kubectl get pvc -n product-api

kubectl describe pvc -n product-api
```

The deployed claim is:

```text
product-web-dp-keys
```

It is mounted inside Product Web at:

```text
/app/keys
```

The shared volume enables both Product Web replicas to access the same Data Protection key ring.

### Why persistent storage is necessary

Without shared persistent storage:

- Replicas can generate different key rings.
- Authentication cookies may fail when requests move between replicas.
- Restarting a pod may lose locally stored keys.
- Users may experience unexpected sign-outs.

The shared volume solves the persistence and multi-replica sharing problem.

### Important storage caveat

Azure Files CSI dynamic provisioning may create supporting storage resources in the AKS managed resource group.

Do not assume every dynamically provisioned storage resource is directly represented as a Terraform resource in the root module.

Inspect PVC and PV status before troubleshooting storage:

```powershell
kubectl get pvc -n product-api

kubectl get pv

kubectl describe pvc product-web-dp-keys -n product-api
```

Do not manually delete the PVC or key files during normal application operation.

---

## 13. Azure Key Vault and Workload Identity

### 13.1 Purpose

The Product Web application uses ASP.NET Core Data Protection.

The project integrates Azure Key Vault so that Data Protection key material can be protected using a Key Vault cryptographic key.

The design avoids placing Azure service principal passwords or client secrets in application configuration.

### 13.2 Azure resources

| Component | Value |
|---|---|
| Key Vault | `kvaksplatformdev` |
| User-assigned identity | `id-product-web-dev` |
| Key | `product-web-data-protection` |
| Key type | RSA 2048 |
| Key operations | `wrapKey`, `unwrapKey` |
| Application | Product Web |
| Kubernetes namespace | `product-api` |
| Service account | `product-web` |
| Federated subject | `system:serviceaccount:product-api:product-web` |
| Federated audience | `api://AzureADTokenExchange` |

The Product Web managed identity has the `Key Vault Crypto User` role at the Key Vault scope.

### 13.3 Workload Identity flow

```text
Product Web Pod
      |
      v
Kubernetes Service Account
      |
      v
Projected Federated Token
      |
      v
Microsoft Entra Workload Identity
      |
      v
User-Assigned Managed Identity
      |
      v
Azure Key Vault
      |
      v
Cryptographic Key Operations
```

The Kubernetes service account is annotated with the managed identity client ID.

The Product Web pod template includes:

```yaml
azure.workload.identity/use: "true"
```

The webhook injects the required environment variables and projected token into the pod.

### 13.4 Verify Workload Identity injection

```powershell
kubectl exec deployment/product-web -n product-api -- printenv |
    Select-String "^AZURE_CLIENT_ID=|^AZURE_TENANT_ID=|^AZURE_FEDERATED_TOKEN_FILE="
```

Expected environment variables include:

- `AZURE_CLIENT_ID`
- `AZURE_TENANT_ID`
- `AZURE_FEDERATED_TOKEN_FILE`

The federated token file is injected into the pod.

Do not print or share the token contents.

### 13.5 Product Web Data Protection configuration

The Product Web application configures:

- Application name: `ProductWeb`
- Key storage directory: `/app/keys`
- Azure Key Vault key identifier from configuration
- `DefaultAzureCredential` for Azure authentication
- Key Vault-based protection for Data Protection keys

The application uses the versionless Key Vault key identifier:

```text
https://kvaksplatformdev.vault.azure.net/keys/product-web-data-protection
```

The identifier is supplied through Kubernetes configuration rather than hardcoded into the application source.

### 13.6 Terraform identity permissions

The identity running Terraform initially encountered a Key Vault RBAC failure while creating the cryptographic key.

The error indicated that the Terraform identity lacked the required key data-plane permission.

The resolution was to temporarily grant the Terraform execution identity the `Key Vault Crypto Officer` role at the Key Vault scope.

The role assignment was created using the signed-in identity and vault resource ID:

```powershell
$userObjectId = az ad signed-in-user show --query id --output tsv

$vaultId = az keyvault show `
    --name kvaksplatformdev `
    --resource-group rg-aks-platform-dev `
    --query id `
    --output tsv
```

The role assignment was then created with the appropriate scope:

```powershell
az role assignment create `
    --assignee-object-id $userObjectId `
    --assignee-principal-type User `
    --role "Key Vault Crypto Officer" `
    --scope $vaultId
```

Allow RBAC propagation time before retrying the Terraform operation.

After the required permission was available:

```powershell
terraform plan -out=product-web-identity-retry.tfplan

terraform apply product-web-identity-retry.tfplan
```

The application identity and Terraform execution identity have different responsibilities:

- Terraform identity: provision Azure infrastructure and create the cryptographic key.
- Product Web managed identity: access the Key Vault cryptographic operations required at runtime.

Do not grant the application identity unnecessary administrative permissions.

The Terraform operator's temporary elevated permission should be reviewed and removed when no longer needed.

### 13.7 Important Data Protection validation limitation

The deployment successfully verified:

- Workload Identity configuration.
- Federated identity token injection.
- Product Web managed identity client ID.
- Key Vault role assignment.
- Key Vault key metadata access.
- The RSA key's advertised `wrapKey` and `unwrapKey` operations.
- Product Web startup with Key Vault Data Protection configuration.

However, the existing Data Protection XML key file in the shared volume was created before Key Vault protection was configured.

The existing XML contained an unencrypted master-key element.

`ProtectKeysWithAzureKeyVault` does not retroactively encrypt an already-created Data Protection key file.

A later manual Key Vault wrap-key test also failed because the attempted REST request used an invalid algorithm parameter. This was not evidence of a successful cryptographic wrap operation.

Therefore:

**The project has Workload Identity and Key Vault integration configured, but the encryption of a newly generated Data Protection key has not been conclusively validated in this deployment.**

Do not treat the old XML key as proof of Key Vault encryption.

Do not delete or expire the existing key merely to force a rotation. Existing authentication cookies may depend on it.

For a production deployment, verify that a newly generated Data Protection key is persisted with the expected encrypted representation and that the application can successfully protect and unprotect data using the configured Key Vault key.

---

## 14. AKS Gateway API and Public Application Access

### 14.1 Gateway installation

The cluster uses AKS Application Routing with Istio Gateway API support.

The AKS cluster was updated using:

```powershell
az aks update `
    --resource-group rg-aks-platform-dev `
    --name aks-platform-dev `
    --enable-gateway-api `
    --enable-app-routing-istio
```

Check Gateway API resources:

```powershell
kubectl get gatewayclass

kubectl get gateways -A

kubectl get httproutes -A
```

Check Istio system pods:

```powershell
kubectl get pods -n aks-istio-system
```

### 14.2 Kubernetes Gateway manifests

The repository contains:

```text
k8s/gateway.yaml
k8s/product-web-route.yaml
```

Apply the Gateway:

```powershell
kubectl apply -f .\k8s\gateway.yaml
```

Apply the Product Web HTTPRoute:

```powershell
kubectl apply -f .\k8s\product-web-route.yaml
```

Inspect the resources:

```powershell
kubectl describe gateway -n product-api

kubectl describe httproute -n product-api

kubectl get gateways,httproutes -n product-api
```

The HTTPRoute directs traffic to the Product Web Kubernetes service.

### 14.3 Public endpoint

The deployed public Gateway IP was:

```text
4.224.68.57
```

Application URL:

```text
http://4.224.68.57/
```

The IP address is deployment-specific and may change if the Gateway infrastructure is recreated.

For a reusable deployment, obtain the current Gateway address from Kubernetes rather than hardcoding the historical value.

Inspect Gateway status and address:

```powershell
kubectl get gateway -n product-api -o wide
```

### 14.4 Network Security Group restriction

The NSG includes an HTTP rule named:

```text
Allow-Gateway-HTTP
```

The source is restricted to the deployment workstation's public IPv4 address using a `/32` CIDR.

The rule allows HTTP traffic on port 80.

Inspect the rules:

```powershell
az network nsg show `
    --resource-group rg-aks-platform-dev `
    --name nsg-snet-aks-dev `
    --query "securityRules[].{Name:name,Priority:priority,Direction:direction,Access:access,Protocol:protocol,Source:sourceAddressPrefix,SourcePrefixes:sourceAddressPrefixes,Destination:destinationAddressPrefix,DestinationPort:destinationPortRange}" `
    --output table
```

If the workstation's public IP changes, the existing rule may stop allowing access.

Check the current public IP:

```powershell
$myPublicIp = (Invoke-RestMethod -Uri "https://api.ipify.org").Trim()

$myPublicIp
```

Update the NSG rule through the appropriate Terraform configuration and apply the reviewed Terraform plan.

Avoid manually changing Terraform-managed resources without reconciling the change in Terraform code and state.

### 14.5 Production considerations

The current public HTTP endpoint is suitable only for a controlled learning demonstration.

Before serving real users:

- Configure HTTPS.
- Use a trusted TLS certificate.
- Configure a DNS name.
- Redirect HTTP to HTTPS.
- Restrict inbound traffic appropriately.
- Review Gateway and NSG exposure.
- Consider WAF protection.
- Use a production-grade ingress and certificate-management approach.

---

## 15. Deploy Product Web with Helm

The Product Web chart is:

```text
helm/product-web
```

Validate the chart:

```powershell
helm lint .\helm\product-web
```

Render the templates:

```powershell
helm template product-web .\helm\product-web `
    --namespace product-api
```

Install or upgrade:

```powershell
helm upgrade --install product-web .\helm\product-web `
    --namespace product-api `
    --wait `
    --timeout 10m
```

Inspect the release:

```powershell
helm status product-web -n product-api

helm list -n product-api
```

Inspect resources:

```powershell
kubectl get deployments,pods,services -n product-api
```

The Product Web deployment uses two replicas and a ClusterIP service.

The application receives its API base URL and Data Protection key identifier through Kubernetes configuration.

The Product Web service is reached through the Gateway API route, not through a direct public NodePort.

### 15.1 Verify Product Web health

The application exposes:

```text
/health
```

The deployed public health endpoint returned HTTP 200:

```powershell
Invoke-WebRequest http://4.224.68.57/health
```

Expected response:

```json
{
  "status": "Healthy",
  "application": "ProductWeb"
}
```

The health endpoint confirms application process availability. It does not independently prove SQL connectivity or all downstream dependencies are healthy.

### 15.2 Local port-forward testing

For troubleshooting without using the public Gateway:

```powershell
kubectl port-forward svc/product-web -n product-api 8081:80
```

Open:

```text
http://localhost:8081/
```

Port forwarding is temporary and stops when the terminal process is stopped.

---

## 16. Application Functionality

### 16.1 Product API

The API is implemented using ASP.NET Core and Entity Framework Core.

Main components:

| File | Responsibility |
|---|---|
| `Program.cs` | Application setup, dependency injection, middleware and routing |
| `Controllers/ProductsController.cs` | Product REST endpoints |
| `Data/AppDbContext.cs` | EF Core database context |
| `Models/Product.cs` | Product entity |
| `Migrations/` | Database schema migrations |
| `Dockerfile` | Container build instructions |

The API provides product CRUD functionality.

Expected endpoint pattern:

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/api/products` | Retrieve products |
| GET | `/api/products/{id}` | Retrieve a product |
| POST | `/api/products` | Create a product |
| PUT | `/api/products/{id}` | Update a product |
| DELETE | `/api/products/{id}` | Delete a product |
| GET | `/health` | API health check |

Verify the exact request and response models in `ProductsController.cs` before integrating another client.

### 16.2 Product Web

The frontend is an ASP.NET Core MVC application.

It provides:

- Product listing.
- Product creation.
- Product details.
- Product editing.
- Product deletion.
- API error handling.
- Health endpoint.

The frontend calls Product API using an injected `HttpClient`.

The API base URL is supplied through configuration.

The frontend does not connect directly to Azure SQL Database. Database operations are performed by Product API.

### 16.3 CRUD validation

The following end-to-end operations were tested through the Product Web user interface:

- Create a product.
- View the product list.
- View product details.
- Edit an existing product.
- Delete a product.

The Delete operation was also validated after resolving the Data Protection key-ring issue.

The API and Web deployments were both running with two replicas.

---

## 17. Prometheus and Grafana Monitoring

### 17.1 Monitoring architecture

The project uses the Prometheus Community `kube-prometheus-stack` Helm chart.

It deploys:

- Prometheus.
- Prometheus Operator.
- kube-state-metrics.
- Node Exporter.
- Grafana.
- Default Kubernetes dashboards and monitoring rules.

Alertmanager is disabled in the current configuration.

### 17.2 Monitoring configuration

Configuration file:

```text
monitoring-values.yaml
```

Important settings:

| Setting | Value |
|---|---|
| Helm release | `monitoring` |
| Namespace | `monitoring` |
| Chart | `kube-prometheus-stack` |
| Chart version | 96.9.5 |
| Prometheus retention | 2 days |
| Grafana persistence | Disabled |
| Grafana service | ClusterIP |
| Alertmanager | Disabled |
| Default dashboards | Enabled |

Resource requests and limits are configured to keep the monitoring stack within the capacity of the learning cluster.

### 17.3 Add the Helm repository

```powershell
helm repo add prometheus-community `
    https://prometheus-community.github.io/helm-charts

helm repo update
```

### 17.4 Install monitoring

From the repository root:

```powershell
helm upgrade --install monitoring `
    prometheus-community/kube-prometheus-stack `
    --namespace monitoring `
    --create-namespace `
    --values .\monitoring-values.yaml `
    --wait `
    --timeout 15m
```

### 17.5 Verify monitoring pods

```powershell
kubectl get pods -n monitoring -o wide
```

Inspect all deployments and services:

```powershell
kubectl get deployments,services -n monitoring
```

Inspect Prometheus:

```powershell
kubectl get statefulsets -n monitoring

kubectl get pods -n monitoring
```

### 17.6 Grafana access

Grafana is exposed as an internal ClusterIP service.

Start port forwarding:

```powershell
kubectl port-forward svc/monitoring-grafana -n monitoring 13000:80
```

Open:

```text
http://localhost:13000
```

Username:

```text
admin
```

Retrieve the generated password securely:

```powershell
$encoded = kubectl get secret monitoring-grafana `
    -n monitoring `
    -o jsonpath="{.data.admin-password}"

[Text.Encoding]::UTF8.GetString(
    [Convert]::FromBase64String($encoded)
)
```

Do not commit or share the password.

### 17.7 Prometheus access

Prometheus is also exposed internally.

Use a local port-forward:

```powershell
kubectl port-forward `
    svc/monitoring-kube-prometheus-prometheus `
    -n monitoring `
    19090:9090
```

Open:

```text
http://localhost:19090/targets
```

The local port `19090` was used because port `9090` was unavailable on the workstation.

### 17.8 Monitoring validation

The following target groups were verified as healthy:

- Grafana.
- Kubernetes API server.
- CoreDNS.
- Kubelet.
- cAdvisor.
- Prometheus Operator.
- Prometheus.
- kube-state-metrics.
- Node Exporter.

The monitored targets were reported as UP.

The Grafana installation also included Kubernetes dashboards, including:

- Kubernetes / Compute Resources / Node (Pods).
- Kubernetes / Compute Resources / Nodes Overview.
- Kubernetes / Compute Resources / Pod.
- Kubernetes / Compute Resources / Workload.
- Kubernetes Controller Manager.
- Kubelet.
- Kubernetes Networking.
- Kubernetes Persistent Volumes.
- Kubernetes Proxy.
- Kubernetes Scheduler.
- Node Exporter dashboards.
- Prometheus Overview.

### 17.9 Monitoring limitations

The current monitoring configuration focuses on Kubernetes infrastructure and workload metrics.

It does not represent a complete application observability solution.

The project does not currently establish comprehensive:

- Product API request metrics.
- Application-level distributed tracing.
- Centralized application log aggregation.
- Business transaction monitoring.
- Alertmanager notification delivery.
- Long-term metrics retention.
- External synthetic monitoring.

Prometheus retention is configured for only two days, and Grafana persistence is disabled.

For production, use durable monitoring storage, alert delivery, log aggregation, application instrumentation, and an appropriate retention policy.

---

## 18. Operational Verification Commands

The following commands are useful when checking the overall environment.

### 18.1 Azure resource group

```powershell
az group show `
    --name rg-aks-platform-dev `
    --output table
```

### 18.2 AKS

```powershell
az aks show `
    --resource-group rg-aks-platform-dev `
    --name aks-platform-dev `
    --output table
```

### 18.3 Nodes

```powershell
kubectl get nodes -o wide
```

### 18.4 All Kubernetes pods

```powershell
kubectl get pods -A
```

### 18.5 Application namespace

```powershell
kubectl get all -n product-api
```

### 18.6 Monitoring namespace

```powershell
kubectl get all -n monitoring
```

### 18.7 Helm releases

```powershell
helm list -A
```

Expected releases:

| Release | Namespace |
|---|---|
| `product-api` | `product-api` |
| `product-web` | `product-api` |
| `monitoring` | `monitoring` |

### 18.8 Product Web logs

```powershell
kubectl logs deployment/product-web -n product-api --since=20m
```

### 18.9 Product API logs

```powershell
kubectl logs deployment/product-api -n product-api --since=20m
```

### 18.10 Pod troubleshooting

```powershell
kubectl describe pod <POD_NAME> -n <NAMESPACE>

kubectl logs <POD_NAME> -n <NAMESPACE>

kubectl logs <POD_NAME> -n <NAMESPACE> --previous
```

Use `--previous` when investigating a container that has restarted.

### 18.11 Deployment rollout

```powershell
kubectl rollout status deployment/product-api -n product-api

kubectl rollout status deployment/product-web -n product-api
```

### 18.12 Helm troubleshooting

```powershell
helm status product-api -n product-api

helm status product-web -n product-api

helm history product-api -n product-api

helm history product-web -n product-api
```

---

## 19. Security Considerations

### Implemented controls

- SQL Server public network access disabled.
- SQL access through Private Endpoint.
- Private DNS for SQL name resolution.
- ACR administrator account disabled.
- AKS uses managed identity for ACR image pulls.
- Product Web uses Workload Identity for Key Vault authentication.
- Product Web has a dedicated user-assigned managed identity.
- Key Vault uses RBAC authorization.
- Kubernetes application services use ClusterIP.
- Gateway HTTP access is restricted by an NSG source IP rule.
- SQL connection string is stored in a Kubernetes Secret rather than application source code.
- Terraform remote state is used.
- Terraform variable files are excluded from Git.

### Security improvements required before production

This is a learning deployment, not a production security baseline.

Before serving real users, implement or evaluate:

1. HTTPS with a trusted certificate.
2. DNS name and certificate lifecycle management.
3. Private AKS API endpoint or controlled administrative access.
4. Strong Kubernetes RBAC and least privilege.
5. Kubernetes Secret encryption at rest.
6. Azure Key Vault secret integration for database credentials.
7. Rotation of database administrator credentials.
8. Dedicated application database identity with least-privilege database permissions.
9. Key Vault cryptographic-operation validation.
10. Data Protection key backup and recovery.
11. Centralized audit logging.
12. Network segmentation and egress controls.
13. Azure Policy and security posture checks.
14. Container vulnerability scanning.
15. Image signing and provenance controls.
16. Resource quotas and pod security controls.
17. Monitoring alerts and log aggregation.
18. Backup and restore testing for Azure SQL.
19. Disaster recovery planning.
20. Cost monitoring and budgets.

### Important distinction

The current application is reachable over HTTP. It should not be considered suitable for handling sensitive production user sessions until HTTPS and the remaining security controls are implemented.

---

## 20. Known Limitations and Shortcomings

The following are known limitations of the implementation and should be understood before reusing it for production.

| Area | Current implementation | Limitation |
|---|---|---|
| AKS API | Public endpoint | Administrative API exposure requires stronger controls |
| Application ingress | Public HTTP | HTTPS and certificate management are not configured |
| SQL | Private Endpoint | SQL administrator credentials are used for the learning setup |
| Kubernetes Secrets | Native Secret | Requires stronger secret lifecycle and encryption controls |
| Data Protection | Azure Files shared key ring and Key Vault integration | Newly generated encrypted key still requires validation |
| Monitoring | Prometheus and Grafana | No long-term metrics storage |
| Grafana | Persistence disabled | Dashboard and configuration changes may not survive recreation |
| Alerting | Alertmanager disabled | No configured alert notification delivery |
| Application metrics | Basic health endpoints | No comprehensive application telemetry |
| Logging | Kubernetes container logs | No centralized log aggregation |
| Availability | Two application replicas | No multi-region deployment |
| AKS capacity | Autoscaling 1–3 nodes | Limited scaling ceiling |
| Database tier | S0 | Not sized or tested for production workload |
| Gateway | HTTP Gateway | No TLS listener configured |
| CI/CD | Not implemented | Image publishing and Helm deployment are manual |
| Backup | No complete disaster recovery implementation | Recovery procedures require further work |
| DNS | Private DNS for SQL | No public application DNS name configured |

### Other operational considerations

- AKS node scaling may change the node count during installation.
- The cluster can become CPU-constrained if monitoring and application workloads exceed the configured capacity.
- Public IP addresses may change when infrastructure is recreated.
- The NSG source-IP allowlist must be updated when the workstation public IP changes.
- Azure Files dynamic provisioning can create resources in the AKS managed resource group.
- The Terraform backend is external to the project and must remain available for future Terraform operations.
- Key Vault soft-delete and purge protection can prevent immediate reuse of the same vault name after deletion.
- The application health endpoint does not prove that all dependencies are healthy.
- Monitoring target status UP does not prove business-level functionality.

---

## 21. Deployment Runbook for a New Environment

The following is the recommended end-to-end deployment sequence.

### Phase 1: Prepare workstation and Azure

1. Install Azure CLI, Terraform, Docker, .NET 10 SDK, kubectl, and Helm.
2. Run `az login`.
3. Select the correct subscription.
4. Verify permissions for infrastructure deployment and Key Vault key creation.
5. Confirm the shared Terraform backend is available.
6. Configure `environments/dev/terraform.tfvars`.

### Phase 2: Deploy Azure infrastructure

```powershell
Set-Location E:\Study\AzureTerraformPiyush\day19\environments\dev

terraform init

terraform fmt -recursive

terraform validate

terraform plan -out=day19.tfplan

terraform apply day19.tfplan

terraform output
```

Review the plan before applying it.

### Phase 3: Connect to AKS

```powershell
az aks get-credentials `
    --resource-group rg-aks-platform-dev `
    --name aks-platform-dev `
    --overwrite-existing

kubectl get nodes
```

### Phase 4: Prepare namespace and SQL Secret

```powershell
kubectl create namespace product-api --dry-run=client -o yaml |
    kubectl apply -f -
```

Create the SQL connection string securely and apply the `product-api-db` Secret using the procedure in Section 10.

### Phase 5: Build and push application images

Build and push Product API and Product Web images using the commands in Section 8.

Verify the image tags in ACR.

### Phase 6: Configure persistent storage

```powershell
kubectl apply -f .\k8s\product-web-keys-pvc.yaml

kubectl get pvc -n product-api
```

Wait for the PVC to reach the expected bound state before proceeding.

### Phase 7: Deploy Product API

```powershell
helm lint .\helm\product-api

helm upgrade --install product-api .\helm\product-api `
    --namespace product-api `
    --wait `
    --timeout 10m
```

Verify migration Job completion and API pod readiness.

### Phase 8: Configure Gateway API

Enable the AKS Gateway API and Istio application routing features if they are not already enabled.

Apply:

```powershell
kubectl apply -f .\k8s\gateway.yaml
```

### Phase 9: Deploy Product Web

```powershell
helm lint .\helm\product-web

helm upgrade --install product-web .\helm\product-web `
    --namespace product-api `
    --wait `
    --timeout 10m
```

Verify both replicas are Ready.

### Phase 10: Configure application routing

```powershell
kubectl apply -f .\k8s\product-web-route.yaml

kubectl get gateway,httproute -n product-api
```

Verify the Gateway public address and the NSG source-IP rule.

### Phase 11: Install monitoring

```powershell
helm repo add prometheus-community `
    https://prometheus-community.github.io/helm-charts

helm repo update

helm upgrade --install monitoring `
    prometheus-community/kube-prometheus-stack `
    --namespace monitoring `
    --create-namespace `
    --values .\monitoring-values.yaml `
    --wait `
    --timeout 15m
```

Verify monitoring pods and Prometheus targets.

### Phase 12: Functional testing

1. Open the public application URL.
2. Create a product.
3. View the product.
4. Edit the product.
5. Delete the product.
6. Verify API health.
7. Verify Product Web health.
8. Inspect application logs.
9. Verify Prometheus targets.
10. Open Grafana dashboards.

---

## 22. Deployment Verification Checklist

Use this checklist before declaring a deployment complete.

### Azure infrastructure

- [ ] Resource group exists.
- [ ] VNet and subnets are provisioned.
- [ ] NSG rules are correct.
- [ ] AKS provisioning state is Succeeded.
- [ ] AKS nodes are Ready.
- [ ] ACR exists.
- [ ] ACR images are available.
- [ ] AKS has ACR Pull permission.
- [ ] SQL Server exists.
- [ ] SQL Database exists.
- [ ] SQL public access is disabled.
- [ ] SQL Private Endpoint is connected.
- [ ] Private DNS configuration is correct.
- [ ] Key Vault exists.
- [ ] Product Web managed identity exists.
- [ ] Workload Identity federation is configured.

### Kubernetes application

- [ ] `product-api` namespace exists.
- [ ] SQL Secret exists.
- [ ] Product Web PVC is Bound.
- [ ] Product API deployment is Ready.
- [ ] Product Web deployment is Ready.
- [ ] API migration Job completed successfully.
- [ ] Product API service is ClusterIP.
- [ ] Product Web service is ClusterIP.
- [ ] Gateway is Ready.
- [ ] HTTPRoute is Accepted and Programmed.
- [ ] Public endpoint is reachable.
- [ ] Health endpoints return HTTP 200.
- [ ] Product CRUD operations work.

### Key Vault and Data Protection

- [ ] Workload Identity environment variables are injected.
- [ ] Federated identity token is mounted.
- [ ] Managed identity is correct.
- [ ] Key Vault role assignment exists.
- [ ] Key metadata is readable.
- [ ] Newly generated Data Protection key encryption is validated.
- [ ] Existing Data Protection keys are retained as required.

### Monitoring

- [ ] Prometheus is Running.
- [ ] Grafana is Running.
- [ ] kube-state-metrics is Running.
- [ ] Node Exporter is Running.
- [ ] Prometheus targets are UP.
- [ ] Grafana dashboards are accessible.
- [ ] Monitoring retention and persistence limitations are understood.

---

## 23. Cleanup and Terraform Destroy

The project infrastructure can be removed after testing.

### 24.1 Before destroying

Confirm the correct subscription:

```powershell
az account show --output table
```

Confirm the correct Terraform directory:

```powershell
Set-Location E:\Study\AzureTerraformPiyush\day19\environments\dev
```

Inspect Terraform state:

```powershell
terraform state list
```

Review the state and confirm that it contains only the Day 19 project resources and their project-specific dependencies.

Confirm that the shared backend resources are not managed by this project's Terraform state.

### 24.2 Review the destroy plan

```powershell
terraform plan -destroy -out=day19-destroy.tfplan
```

Review every resource marked for deletion.

Do not proceed if the plan includes:

- Shared Terraform state storage.
- Resources belonging to another project.
- Resources outside the Day 19 environment.

### 24.3 Execute destroy

```powershell
terraform apply day19-destroy.tfplan
```

This removes the Terraform-managed Day 19 Azure infrastructure.

The AKS cluster deletion also removes the Kubernetes environment and its in-cluster application and monitoring workloads.

If Terraform reports a dependency failure involving dynamically provisioned storage, inspect the remaining PVCs and PVs before deciding on the next cleanup action. Do not delete the shared Terraform backend.

### 24.4 Verify deletion

```powershell
az group show `
    --name rg-aks-platform-dev `
    --output table
```

If the resource group no longer exists, Azure will return a resource-not-found response.

You can also inspect remaining resources:

```powershell
az resource list `
    --resource-group rg-aks-platform-dev `
    --output table
```

### 24.5 Key Vault soft-delete consideration

The Key Vault uses soft delete and purge protection.

Destroying the Terraform-managed vault does not necessarily make its name immediately available for reuse.

The deleted vault may remain recoverable during its retention period. Purge protection prevents immediate permanent deletion during that period.

Do not assume a recreated environment can immediately reuse the same Key Vault name.

### 24.6 Preserve project files and backend

After cleanup, retain:

- Terraform modules.
- Terraform environment configuration.
- Helm charts.
- Kubernetes manifests.
- Application source code.
- Dockerfiles.
- Monitoring configuration.
- Documentation and architecture diagrams.

Do not delete the shared Terraform backend or remote state storage account.

---

## 25. Final Deployment Results

The following results were verified during the Day 19 implementation.

| Validation | Result |
|---|---|
| Terraform validation | Successful |
| Azure infrastructure provisioning | Successful |
| AKS provisioning | Successful |
| AKS node readiness | Verified |
| ACR integration | Verified |
| Product API image deployment | Successful |
| Product Web image deployment | Successful |
| Product API replicas | 2 Running |
| Product Web replicas | 2 Running |
| Product API CRUD | Verified |
| Product Web CRUD | Verified |
| SQL private endpoint configuration | Deployed |
| SQL public access disabled | Verified |
| Gateway public endpoint | Verified |
| Product Web health endpoint | HTTP 200 |
| Product API and Web services | ClusterIP |
| Workload Identity injection | Verified |
| Key Vault role assignment | Verified |
| Key Vault key metadata | Verified |
| New Data Protection key encryption | Pending conclusive validation |
| Prometheus installation | Successful |
| Grafana installation | Successful |
| Prometheus scrape targets | UP |
| Kubernetes dashboards | Available |

### Final application endpoint from the completed deployment

```text
http://4.224.68.57/
```

The address is specific to the deployed instance and should not be assumed to remain the same after infrastructure recreation.

---

## 26. Conclusion

This project demonstrates how to build and deploy a modular Azure infrastructure platform for a containerized three-tier application.

It combines Terraform-managed Azure resources with Kubernetes orchestration, Docker image publishing, Helm deployments, private database connectivity, managed identity-based Azure authentication, and Prometheus/Grafana monitoring.

The application successfully demonstrated product creation, retrieval, update, and deletion through the browser-based interface.

The implementation also highlighted important operational lessons involving Terraform saved plans, Azure RBAC data-plane permissions, Kubernetes capacity planning, PowerShell quoting, SQL Secret handling, persistent Data Protection key rings, Gateway routing, and monitoring validation.

The repository is retained as a reusable deployment reference. Infrastructure can be recreated using the Terraform, Helm, Kubernetes, and application configuration documented here.

For production use, complete the security, encryption validation, HTTPS, observability, backup, and disaster recovery improvements described in this document.
