# Phase 3: Azure Government Cloud Migration Plan

## 🎯 Migration Overview

This guide covers migrating the modernized .NET 8 application to **Azure Government Cloud**, including App Service deployment and SQL Database migration.

## 🏛️ Azure Government Specific Considerations

### Key Differences from Azure Commercial

| Aspect | Azure Commercial | Azure Government |
|--------|-----------------|------------------|
| Portal | portal.azure.com | portal.azure.us |
| Azure AD | login.microsoftonline.com | login.microsoftonline.us |
| Resource Manager | management.azure.com | management.usgovcloudapi.net |
| SQL Database | database.windows.net | database.usgovcloudapi.net |
| Available Regions | 60+ regions | 8 Government regions |
| Compliance | Various | FedRAMP High, DoD IL2-6, CJIS |

### Azure Government Regions

```
Primary Regions:
- US Gov Virginia (recommended for East Coast)
- US Gov Arizona (recommended for West Coast)
- US Gov Texas

DoD Regions (restricted):
- US DoD East
- US DoD Central

Additional:
- US Sec East
- US Sec West
- US Sec West Central
```

## 🏗️ Target Architecture on Azure Government

```
┌────────────────────────────────────────────────────────────┐
│                    Azure Government                         │
│                                                              │
│  ┌────────────────────────────────────────────────┐        │
│  │           Resource Group: rg-empapp-prod       │        │
│  │                                                 │        │
│  │  ┌──────────────────────────┐                  │        │
│  │  │   App Service Plan       │                  │        │
│  │  │   (P1v3 - Windows)       │                  │        │
│  │  │                          │                  │        │
│  │  │  ┌────────────────────┐  │                  │        │
│  │  │  │  App Service       │  │                  │        │
│  │  │  │  (Web App)         │──┼──┐               │        │
│  │  │  │  .NET 8 Runtime    │  │  │               │        │
│  │  │  └────────────────────┘  │  │               │        │
│  │  └──────────────────────────┘  │               │        │
│  │                                 │               │        │
│  │  ┌──────────────────────────┐  │               │        │
│  │  │  Azure SQL Database      │◄─┘               │        │
│  │  │  (Standard S1)           │                  │        │
│  │  │                          │                  │        │
│  │  └──────────────────────────┘                  │        │
│  │                                                 │        │
│  │  ┌──────────────────────────┐                  │        │
│  │  │  Key Vault              │                  │        │
│  │  │  (Secrets, Conn Strings) │                  │        │
│  │  └──────────────────────────┘                  │        │
│  │                                                 │        │
│  │  ┌──────────────────────────┐                  │        │
│  │  │  Application Insights    │                  │        │
│  │  │  (Monitoring & Logging)  │                  │        │
│  │  └──────────────────────────┘                  │        │
│  │                                                 │        │
│  │  ┌──────────────────────────┐                  │        │
│  │  │  Log Analytics Workspace │                  │        │
│  │  └──────────────────────────┘                  │        │
│  └─────────────────────────────────────────────────┘        │
└──────────────────────────────────────────────────────────────┘
```

## 🔧 Azure CLI Configuration for Azure Government

### Configure Azure CLI

```powershell
# Set cloud environment to Azure Government
az cloud set --name AzureUSGovernment

# Login to Azure Government
az login

# Verify you're in the correct cloud
az cloud show

# Set default subscription
az account set --subscription "Your-Subscription-ID"

# Verify current subscription
az account show
```

**Copilot Prompt:**
```
Generate Azure CLI commands to configure my environment for Azure Government cloud 
and create a resource group in US Gov Virginia
```

## 📋 Pre-Migration Checklist

### Azure Subscription Requirements
- [ ] Azure Government subscription is active
- [ ] Appropriate permissions (Contributor or Owner role)
- [ ] Subscription limits verified (cores, resources)
- [ ] Budget alerts configured

### Compliance & Security
- [ ] FedRAMP compliance requirements reviewed
- [ ] Data classification documented
- [ ] Security baseline defined
- [ ] Network security requirements identified

### Application Readiness
- [ ] Application modernized to .NET 8
- [ ] All tests passing locally
- [ ] Connection strings parameterized
- [ ] Secrets moved to configuration (not hardcoded)
- [ ] Database migration scripts prepared

## 🚀 Step-by-Step Migration

### Step 1: Create Azure Resources using Bicep

**Using GitHub Copilot to generate IaC:**

**Copilot Prompt:**
```
Create a Bicep template for Azure Government that provisions:
- App Service Plan (P1v3 Windows)
- App Service with .NET 8 runtime
- Azure SQL Server and Database (Standard S1)
- Application Insights
- Key Vault
- Configure all resources with tags and diagnostic settings
- Use managed identity for App Service to access Key Vault
```

**Deploy Resources:**

```powershell
# Variables
$resourceGroup = "rg-empapp-prod"
$location = "usgovvirginia"
$environment = "production"

# Create resource group
az group create `
    --name $resourceGroup `
    --location $location `
    --tags Environment=$environment Project=EmployeeApp

# Deploy Bicep template
az deployment group create `
    --resource-group $resourceGroup `
    --template-file .\infrastructure\bicep\main.bicep `
    --parameters environment=$environment
```

### Step 2: Database Migration to Azure SQL

#### Option 1: Using Azure Database Migration Service

```powershell
# Export schema and data from on-prem SQL Server
SqlPackage.exe /Action:Export `
    /SourceServerName:localhost `
    /SourceDatabaseName:EmployeeDB `
    /TargetFile:EmployeeDB.bacpac

# Import to Azure SQL Database
SqlPackage.exe /Action:Import `
    /SourceFile:EmployeeDB.bacpac `
    /TargetServerName:your-server.database.usgovcloudapi.net `
    /TargetDatabaseName:EmployeeDB `
    /TargetUser:sqladmin `
    /TargetPassword:YourPassword
```

#### Option 2: Using EF Core Migrations

```powershell
# Create initial migration (if not exists)
dotnet ef migrations add InitialCreate

# Update connection string in appsettings.json to point to Azure SQL
# Then apply migration
dotnet ef database update --connection "Server=tcp:your-server.database.usgovcloudapi.net,1433;Initial Catalog=EmployeeDB;..."
```

**Copilot Prompt:**
```
Generate a PowerShell script to migrate my on-premises SQL Server database 
to Azure SQL Database in Azure Government using SqlPackage
```

### Step 3: Configure Application Settings

#### Store Secrets in Azure Key Vault

```powershell
# Get Key Vault name
$keyVaultName = "kv-empapp-prod"

# Add SQL connection string to Key Vault
az keyvault secret set `
    --vault-name $keyVaultName `
    --name "ConnectionStrings--EmployeeConnection" `
    --value "Server=tcp:sql-empapp-prod.database.usgovcloudapi.net,1433;Initial Catalog=EmployeeDB;Authentication=Active Directory Managed Identity;"

# Add application insights key
az keyvault secret set `
    --vault-name $keyVaultName `
    --name "ApplicationInsights--ConnectionString" `
    --value "InstrumentationKey=your-key;IngestionEndpoint=https://usgovvirginia-0.in.applicationinsights.azure.us/"
```

#### Configure App Service to use Key Vault

```powershell
# Enable managed identity for App Service
az webapp identity assign `
    --resource-group $resourceGroup `
    --name "app-empapp-prod"

# Get the managed identity principal ID
$principalId = az webapp identity show `
    --resource-group $resourceGroup `
    --name "app-empapp-prod" `
    --query principalId -o tsv

# Grant App Service access to Key Vault
az keyvault set-policy `
    --name $keyVaultName `
    --object-id $principalId `
    --secret-permissions get list
```

#### Update appsettings.json for Azure

**appsettings.Production.json:**
```json
{
  "Logging": {
    "LogLevel": {
      "Default": "Information",
      "Microsoft.AspNetCore": "Warning"
    },
    "ApplicationInsights": {
      "LogLevel": {
        "Default": "Information"
      }
    }
  },
  "ConnectionStrings": {
    "EmployeeConnection": "Will be overridden by Key Vault"
  },
  "ApplicationInsights": {
    "ConnectionString": "Will be overridden by Key Vault"
  },
  "ApplicationSettings": {
    "ApplicationName": "Employee Management System",
    "MaxPageSize": 50
  }
}
```

**Update Program.cs to use Key Vault:**

```csharp
var builder = WebApplication.CreateBuilder(args);

// Add Azure Key Vault configuration
if (builder.Environment.IsProduction())
{
    var keyVaultEndpoint = new Uri(builder.Configuration["KeyVaultUri"]);
    builder.Configuration.AddAzureKeyVault(
        keyVaultEndpoint, 
        new DefaultAzureCredential());
}

// Add Application Insights
builder.Services.AddApplicationInsightsTelemetry();

// Rest of configuration...
```

**Copilot Prompt:**
```
Show me how to configure my .NET 8 application to read secrets from 
Azure Key Vault using managed identity in Azure Government
```

### Step 4: Deploy Application to Azure App Service

#### Method 1: Using Azure CLI

```powershell
# Build the application
dotnet publish -c Release -o ./publish

# Create a zip file
Compress-Archive -Path ./publish/* -DestinationPath ./app.zip

# Deploy to App Service
az webapp deployment source config-zip `
    --resource-group $resourceGroup `
    --name "app-empapp-prod" `
    --src ./app.zip
```

#### Method 2: Using GitHub Actions (Recommended)

See [Deployment Guide](04-deployment-guide.md) for CI/CD setup.

### Step 5: Configure App Service Settings

```powershell
# Set required configuration
az webapp config appsettings set `
    --resource-group $resourceGroup `
    --name "app-empapp-prod" `
    --settings `
        ASPNETCORE_ENVIRONMENT="Production" `
        KeyVaultUri="https://kv-empapp-prod.vault.usgovcloudapi.net/" `
        WEBSITE_RUN_FROM_PACKAGE="1"

# Configure .NET runtime
az webapp config set `
    --resource-group $resourceGroup `
    --name "app-empapp-prod" `
    --net-framework-version "v8.0"

# Enable HTTPS only
az webapp update `
    --resource-group $resourceGroup `
    --name "app-empapp-prod" `
    --https-only true

# Configure logging
az webapp log config `
    --resource-group $resourceGroup `
    --name "app-empapp-prod" `
    --application-logging filesystem `
    --detailed-error-messages true `
    --failed-request-tracing true `
    --web-server-logging filesystem
```

### Step 6: Configure SQL Database Security

```powershell
# Configure firewall rules (for initial setup)
az sql server firewall-rule create `
    --resource-group $resourceGroup `
    --server "sql-empapp-prod" `
    --name "AllowAppService" `
    --start-ip-address 0.0.0.0 `
    --end-ip-address 0.0.0.0

# Enable Azure services access
az sql server firewall-rule create `
    --resource-group $resourceGroup `
    --server "sql-empapp-prod" `
    --name "AllowAzureServices" `
    --start-ip-address 0.0.0.0 `
    --end-ip-address 0.0.0.0

# Configure Azure AD authentication
az sql server ad-admin create `
    --resource-group $resourceGroup `
    --server-name "sql-empapp-prod" `
    --display-name "SQL Admins" `
    --object-id "your-ad-group-id"
```

### Step 7: Test Deployment

```powershell
# Get the App Service URL
$appUrl = az webapp show `
    --resource-group $resourceGroup `
    --name "app-empapp-prod" `
    --query "defaultHostName" -o tsv

# Test the application
Start-Process "https://$appUrl"

# Check application logs
az webapp log tail `
    --resource-group $resourceGroup `
    --name "app-empapp-prod"
```

## 🔒 Security Hardening

### Network Security

#### Option 1: Virtual Network Integration

```powershell
# Create VNet and subnet
az network vnet create `
    --resource-group $resourceGroup `
    --name "vnet-empapp" `
    --address-prefix 10.0.0.0/16 `
    --subnet-name "snet-appservice" `
    --subnet-prefix 10.0.1.0/24

# Integrate App Service with VNet
az webapp vnet-integration add `
    --resource-group $resourceGroup `
    --name "app-empapp-prod" `
    --vnet "vnet-empapp" `
    --subnet "snet-appservice"
```

#### Option 2: Private Endpoints

```powershell
# Create private endpoint for SQL Database
az network private-endpoint create `
    --resource-group $resourceGroup `
    --name "pe-sql-empapp" `
    --vnet-name "vnet-empapp" `
    --subnet "snet-privateendpoints" `
    --private-connection-resource-id "/subscriptions/.../sqlServer/sql-empapp-prod" `
    --group-id sqlServer `
    --connection-name "sql-privatelink"
```

### Application Security

1. **Enable Managed Identity** ✅ (Already done)
2. **Use Key Vault References** ✅ (Already done)
3. **Enable HTTPS Only** ✅ (Already done)
4. **Configure CORS (if needed)**

```csharp
// In Program.cs
builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowSpecificOrigins",
        builder =>
        {
            builder.WithOrigins("https://yourdomain.gov")
                   .AllowAnyHeader()
                   .AllowAnyMethod();
        });
});

app.UseCors("AllowSpecificOrigins");
```

## 📊 Monitoring & Diagnostics

### Configure Application Insights

**Update Program.cs:**

```csharp
builder.Services.AddApplicationInsightsTelemetry(options =>
{
    options.ConnectionString = builder.Configuration["ApplicationInsights:ConnectionString"];
    options.EnableAdaptiveSampling = true;
    options.EnableQuickPulseMetricStream = true;
});
```

### Create Alerts

```powershell
# Create action group
az monitor action-group create `
    --resource-group $resourceGroup `
    --name "ag-empapp-alerts" `
    --short-name "empapp" `
    --email-receiver "admin@youragency.gov" admin

# Create metric alert for high CPU
az monitor metrics alert create `
    --resource-group $resourceGroup `
    --name "High CPU Alert" `
    --scopes "/subscriptions/.../app-empapp-prod" `
    --condition "avg Percentage CPU > 80" `
    --window-size 5m `
    --evaluation-frequency 1m `
    --action "ag-empapp-alerts"

# Create alert for failed requests
az monitor metrics alert create `
    --resource-group $resourceGroup `
    --name "Failed Requests Alert" `
    --scopes "/subscriptions/.../app-empapp-prod" `
    --condition "total Http5xx > 10" `
    --window-size 5m `
    --action "ag-empapp-alerts"
```

## 💰 Cost Optimization

### Recommended SKUs for Different Environments

| Environment | App Service Plan | SQL Database | Estimated Monthly Cost |
|-------------|-----------------|--------------|----------------------|
| Development | B1 (Basic) | Basic (5 DTU) | ~$55 |
| Staging | S1 (Standard) | S0 (10 DTU) | ~$145 |
| Production | P1v3 (Premium) | S1 (20 DTU) | ~$340 |

### Cost Saving Tips

1. **Auto-scaling**: Configure based on metrics
2. **Reserved Instances**: 1-3 year commitments (up to 72% savings)
3. **Dev/Test Pricing**: For non-production environments
4. **Shutdown schedules**: For dev/test environments

```powershell
# Configure autoscale
az monitor autoscale create `
    --resource-group $resourceGroup `
    --resource "app-empapp-prod" `
    --resource-type "Microsoft.Web/serverfarms" `
    --name "autoscale-empapp" `
    --min-count 1 `
    --max-count 3 `
    --count 1

az monitor autoscale rule create `
    --resource-group $resourceGroup `
    --autoscale-name "autoscale-empapp" `
    --condition "Percentage CPU > 70 avg 5m" `
    --scale out 1
```

## ✅ Migration Checklist

### Pre-Migration
- [ ] Azure Gov subscription configured
- [ ] Resource group created
- [ ] All Azure resources provisioned
- [ ] Key Vault configured with secrets
- [ ] Managed identity enabled and configured
- [ ] Network security configured

### Database Migration
- [ ] Database backed up
- [ ] Schema exported
- [ ] Data migrated to Azure SQL
- [ ] Connection strings updated
- [ ] Database firewall configured
- [ ] Test queries executed successfully

### Application Deployment
- [ ] Application built and published
- [ ] Deployed to App Service
- [ ] Environment variables configured
- [ ] Application Insights connected
- [ ] Health check endpoint responding

### Post-Migration
- [ ] Smoke tests passed
- [ ] Performance testing completed
- [ ] Monitoring and alerts configured
- [ ] Documentation updated
- [ ] Team trained on new environment
- [ ] Rollback plan documented

## 🐛 Troubleshooting

### Common Issues

#### Issue 1: Unable to connect to Azure SQL Database

**Solution:**
```powershell
# Check firewall rules
az sql server firewall-rule list `
    --resource-group $resourceGroup `
    --server "sql-empapp-prod"

# Add your IP temporarily for testing
az sql server firewall-rule create `
    --resource-group $resourceGroup `
    --server "sql-empapp-prod" `
    --name "MyIP" `
    --start-ip-address YOUR_IP `
    --end-ip-address YOUR_IP
```

#### Issue 2: App Service can't access Key Vault

**Solution:**
```powershell
# Verify managed identity is enabled
az webapp identity show --resource-group $resourceGroup --name "app-empapp-prod"

# Verify Key Vault access policy
az key vault show --name $keyVaultName --query "properties.accessPolicies"
```

#### Issue 3: Application Insights not receiving data

**Solution:**
```csharp
// Verify connection string is correct (Azure Gov endpoint)
// Should end with: .applicationinsights.azure.us
"ApplicationInsights": {
  "ConnectionString": "InstrumentationKey=...;IngestionEndpoint=https://usgovvirginia-0.in.applicationinsights.azure.us/"
}
```

## 🔄 Rollback Plan

In case of issues:

1. **Immediate rollback**: Point traffic back to on-prem
2. **Database rollback**: Restore from backup
3. **Application rollback**: Deploy previous version

```powershell
# Rollback to previous deployment
az webapp deployment source config-zip `
    --resource-group $resourceGroup `
    --name "app-empapp-prod" `
    --src ./previous-version.zip
```

## 🎯 Success Criteria

- [ ] Application accessible via Azure Gov App Service URL
- [ ] All features functional (CRUD operations working)
- [ ] Database successfully migrated and accessible
- [ ] Secrets managed through Key Vault
- [ ] Monitoring and logging active in App Insights
- [ ] Performance meets or exceeds on-prem baseline
- [ ] Zero data loss during migration
- [ ] Security policies enforced

## 🔜 Next Steps

1. Complete the deployment using these steps
2. Set up CI/CD pipeline (see [Deployment Guide](04-deployment-guide.md))
3. Perform load testing
4. Train operations team
5. Schedule go-live date
6. Decommission on-premises infrastructure

---

**Estimated Migration Time:** 1-2 weeks  
**Recommended Approach:** Blue-green deployment for zero downtime
