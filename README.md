# Dynatrace Infrastructure Deployment

This repository contains Terraform configurations for deploying Dynatrace monitoring infrastructure on Azure. The infrastructure is organized into three layers: Foundation, ActiveGate, and Synthetic ActiveGate.

## 🏗️ Architecture Overview

The infrastructure is designed using a layered approach:

- **Foundation Layer**: Shared networking components (VNet, subnets, resource groups)
- **ActiveGate Layer**: Linux VMs for Dynatrace ActiveGate deployment
- **Synthetic ActiveGate Layer**: Windows VMs for Dynatrace Synthetic monitoring

## 📁 Repository Structure

```
dynatrace/
├── README.md
├── .gitignore
├── terraform.tfvars.example
├── foundation/
│   ├── main.tf                    # Foundation infrastructure
│   ├── variables.tf               # Foundation variables
│   └── outputs.tf                 # Foundation outputs
├── activegate/
│   ├── activegate.tf             # ActiveGate infrastructure
│   ├── variables.tf              # ActiveGate variables
│   ├── outputs.tf                # ActiveGate outputs
│   ├── README.md
│   └── scripts/
│       └── dynatrace-install.sh  # ActiveGate installation script
└── synthetic-activegate/
    ├── syntheticactivegate.tf    # Synthetic ActiveGate infrastructure
    ├── variables.tf              # Synthetic ActiveGate variables
    ├── outputs.tf                # Synthetic ActiveGate outputs
    ├── README.md
    └── scripts/
        └── dynatrace-install.ps1 # Synthetic ActiveGate installation script
```

**Note**: Environment-specific tfvars files (`.nonprod`, `.prod`) should be created in each layer directory as needed.

## 🚀 Getting Started

### Prerequisites

- **Terraform**: v1.0 or later
- **Azure CLI**: Latest version
- **SSH Keys**: Configured for Azure DevOps access
- **Dynatrace Account**: With API tokens and environment ID

### Authentication Setup

1. **Azure Authentication**:
   ```powershell
   az login
   az account set --subscription "<subscription-id>"
   ```

2. **SSH Key Setup** (for module access):
   ```powershell
   # Generate SSH key if not exists
   ssh-keygen -t rsa -b 4096 -C "your-email@company.com"
   
   # Add to Azure DevOps SSH keys
   Get-Content ~/.ssh/id_rsa.pub
   ```

## 🔧 Configuration

### Environment-Specific Configurations

The project supports multiple environments through separate tfvars files:

- `terraform.tfvars.nonprod` - Development/Testing environment
- `terraform.tfvars.prod` - Production environment

### Required Variables

Before deployment, update the following in your tfvars files:

#### Foundation Layer
- `environment`: Environment name (prod, nonprod)
- `location`: Azure region
- `inputs.resource_groups`: Resource group configurations
- `inputs.virtualnetwork`: Virtual network settings
- `inputs.subnets`: Subnet configurations
- `inputs.management_services`: Management subscription resources (Log Analytics, RSV, Key Vault)

#### ActiveGate Layer
- `dynatrace_environment_id`: Your Dynatrace environment ID
- `vm_admin_username`: VM administrator username
- `vm_admin_password_secret_name`: Key Vault secret name for admin password
- `dynatrace_api_token_secret_name`: Key Vault secret name for API token
- `enable_backup`: Enable/disable VM backup (true for prod, false for nonprod)
- `enable_diagnostics`: Enable/disable diagnostics to Log Analytics

#### Synthetic ActiveGate Layer
- `dynatrace_environment_id`: Your Dynatrace environment ID
- `vm_admin_username`: VM administrator username
- `vm_admin_password_secret_name`: Key Vault secret name for admin password
- `dynatrace_api_token_secret_name`: Key Vault secret name for API token
- `enable_backup`: Enable/disable VM backup (true for prod, false for nonprod)
- `enable_diagnostics`: Enable/disable diagnostics to Log Analytics

## 🚀 Deployment

### Prerequisites for Deployment

Before deploying, ensure the following:

1. **Create Key Vault Secrets** in your management Key Vault:
   ```powershell
   # Create secrets for ActiveGate
   az keyvault secret set --vault-name "kv-mgmt-[env]-[region]-01" --name "dynatrace-activegate-admin-password" --value "YourSecurePassword"
   az keyvault secret set --vault-name "kv-mgmt-[env]-[region]-01" --name "dynatrace-activegate-api-token" --value "dt0c01.your.api.token"
   
   # Create secrets for Synthetic ActiveGate
   az keyvault secret set --vault-name "kv-mgmt-[env]-[region]-01" --name "dynatrace-syntheticactivegate-admin-password" --value "YourSecurePassword"
   az keyvault secret set --vault-name "kv-mgmt-[env]-[region]-01" --name "dynatrace-syntheticactivegate-api-token" --value "dt0c01.your.api.token"
   ```

2. **Configure Access Permissions** for the deployment service principal to access management services

3. **Create environment-specific tfvars files** in each layer directory using the provided sample files

### Step 1: Create Environment Configuration Files

Create tfvars files for your target environment in each layer:

```powershell
# Foundation layer (copy and modify sample files)
copy "foundation/terraform.tfvars.nonprod.sample" "foundation/terraform.tfvars.nonprod"
copy "foundation/terraform.tfvars.prod.sample" "foundation/terraform.tfvars.prod"

# ActiveGate layer  
copy "activegate/terraform.tfvars.nonprod.sample" "activegate/terraform.tfvars.nonprod"
copy "activegate/terraform.tfvars.prod.sample" "activegate/terraform.tfvars.prod"

# Synthetic ActiveGate layer
copy "synthetic-activegate/terraform.tfvars.nonprod.sample" "synthetic-activegate/terraform.tfvars.nonprod"
copy "synthetic-activegate/terraform.tfvars.prod.sample" "synthetic-activegate/terraform.tfvars.prod"
```

### Step 2: Deploy Foundation Layer

```powershell
# Navigate to foundation directory
cd foundation

# Initialize Terraform
terraform init

# Plan deployment (Non-Prod)
terraform plan -var-file="terraform.tfvars.nonprod"

# Deploy (Non-Prod)
terraform apply -var-file="terraform.tfvars.nonprod"

# Plan deployment (Production)
terraform plan -var-file="terraform.tfvars.prod"

# Deploy (Production)
terraform apply -var-file="terraform.tfvars.prod"
```

### Step 3: Deploy OneAgent Layer

```powershell
# Navigate to oneagent directory
cd ../oneagent

# Initialize Terraform
terraform init

# Deploy with environment-specific configuration
terraform plan -var-file="terraform.tfvars.nonprod"
terraform apply -var-file="terraform.tfvars.nonprod"
```

### Step 4: Deploy Synthetic Agent Layer

```powershell
# Navigate to synthetic agent directory
cd "../synthetic agent"

# Initialize Terraform
terraform init

# Deploy with environment-specific configuration
terraform plan -var-file="terraform.tfvars.nonprod"
terraform apply -var-file="terraform.tfvars.nonprod"
```

## 🏗️ Infrastructure Components

### Foundation Layer
- **Resource Groups**: Container for all Dynatrace resources
- **Virtual Network**: Isolated network environment
- **Subnets**: 
  - OneAgent subnet (`10.x.1.0/24`)
  - Synthetic Agent subnet (`10.x.2.0/24`)
  - Private Endpoint subnet (`10.x.3.0/24`)

### OneAgent Layer
- **Linux Virtual Machines**: Ubuntu 20.04 LTS
- **Network Security Groups**: Security rules for OneAgent communication
- **Load Balancer**: Internal load balancer for high availability
- **Availability Set**: Fault tolerance across update/fault domains
- **User Defined Routes**: Custom routing configuration

### Synthetic Agent Layer
- **Windows Virtual Machines**: Windows Server 2022
- **Network Security Groups**: Security rules for Synthetic monitoring
- **Load Balancer**: Internal load balancer for high availability
- **Availability Set**: Fault tolerance across update/fault domains
- **User Defined Routes**: Custom routing configuration

## 🔒 Security Features

- **Network Segmentation**: Separate subnets for different agent types
- **NSG Rules**: Restrictive network security group rules
- **Private Networking**: No direct internet access to VMs
- **Azure Key Vault Integration**: Secure storage and retrieval of credentials and API tokens
- **Compliance Tags**: Comprehensive tagging for governance
- **Cross-Subscription Access**: Secure integration with management services

## 🏗️ Management Services Integration

This infrastructure leverages shared management services for enterprise governance:

- **Log Analytics Workspace**: Centralized logging and monitoring
  - VM diagnostics and performance metrics
  - Security and operational insights
  - Integration with Azure Monitor and Sentinel

- **Recovery Services Vault**: Enterprise backup and disaster recovery
  - Automated VM backups with configurable policies
  - Point-in-time recovery capabilities
  - Cross-region backup replication

- **Azure Key Vault**: Secure credential management
  - VM administrator passwords
  - Dynatrace API tokens
  - Certificate and key management
  - Role-based access control (RBAC)

## 🌍 Environment Differences

| Feature | Non-Production | Production |
|---------|----------------|------------|
| **VM Count** | 1 per service | 2 per service |
| **VM Size** | Standard_B2s | Standard_D2s_v3 |
| **Network** | 10.1.0.0/16 | 10.0.0.0/16 |
| **Backup** | Disabled | Enabled |
| **Compliance** | Basic | Full compliance tags |
| **Monitoring** | Basic | Enhanced |

## 🔧 Maintenance

### Updating Terraform Modules

Modules are sourced from Azure DevOps:
```
git::ssh://git@ssh.dev.azure.com/v3/2GTHR/ALZ-Infra/terraform-modules//[module-path]
```

To update modules:
```powershell
terraform get -update
terraform init -upgrade
```

### Cleanup

To destroy infrastructure:
```powershell
# Destroy in reverse order
cd "synthetic agent"
terraform destroy -var-file="terraform.tfvars.nonprod"

cd ../oneagent
terraform destroy -var-file="terraform.tfvars.nonprod"

cd ../foundation
terraform destroy -var-file="terraform.tfvars.nonprod"
```

## 📚 Additional Resources

- [Dynatrace Documentation](https://www.dynatrace.com/support/help/)
- [Azure Landing Zone Best Practices](https://docs.microsoft.com/en-us/azure/cloud-adoption-framework/)
- [Terraform Azure Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)

## 🤝 Contributing

1. Create feature branch from `main`
2. Make changes and test in non-prod environment
3. Update documentation if needed
4. Submit pull request for review

## 📞 Support

For issues or questions:
- **Platform Team**: platform-team@company.com
- **Azure Support**: Create Azure support ticket
- **Dynatrace Support**: Contact Dynatrace support portal

## 📋 Changelog

| Version | Date | Changes |
|---------|------|---------|
| 1.0.0 | 2025-01-XX | Initial release with foundation, oneagent, and synthetic layers |

---

**⚠️ Important Notes:**
- Always test changes in non-production environment first
- Review security configurations before production deployment
- Ensure SSH keys are properly configured for module access
- Store sensitive information in Azure Key Vault, not in tfvars files