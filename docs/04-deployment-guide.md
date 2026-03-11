# Phase 4: Deployment Guide & CI/CD Configuration

## 🎯 Overview

This guide covers setting up continuous integration and continuous deployment (CI/CD) for the modernized Employee Management application to Azure Government Cloud using **GitHub Actions**.

## 🔄 CI/CD Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                      GitHub Repository                       │
│                                                               │
│  Developer pushes code                                       │
│         │                                                     │
│         ▼                                                     │
│  ┌─────────────────────────────────────┐                    │
│  │      GitHub Actions Workflow        │                    │
│  │                                      │                    │
│  │  1. Build & Test (.NET 8)          │                    │
│  │  2. Security Scan (CodeQL)          │                    │
│  │  3. Create Artifact                 │                    │
│  │  4. Deploy to Azure Gov             │                    │
│  └──────────────┬──────────────────────┘                    │
└─────────────────┼───────────────────────────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────────────────────────┐
│              Azure Government Cloud                          │
│                                                               │
│  ┌──────────────┐     ┌────────────────┐                   │
│  │ App Service  │◄────│ GitHub Actions │                   │
│  │  (Staging)   │     │   Runner       │                   │
│  └──────┬───────┘     └────────────────┘                   │
│         │                                                    │
│         │ Manual Approval Required                          │
│         │                                                    │
│         ▼                                                    │
│  ┌──────────────┐                                           │
│  │ App Service  │                                           │
│  │ (Production) │                                           │
│  └──────────────┘                                           │
└─────────────────────────────────────────────────────────────┘
```

## 🔐 Prerequisites Setup

### 1. Create Azure Service Principal

```powershell
# Login to Azure Government
az cloud set --name AzureUSGovernment
az login

# Set variables
$subscriptionId = "your-subscription-id"
$resourceGroup = "rg-empapp-prod"
$appName = "sp-github-actions-empapp"

# Set subscription
az account set --subscription $subscriptionId

# Create service principal
$sp = az ad sp create-for-rbac `
    --name $appName `
    --role Contributor `
    --scopes /subscriptions/$subscriptionId/resourceGroups/$resourceGroup `
    --sdk-auth

# Output will be JSON credentials - save this for GitHub Secrets
Write-Host $sp
```

**Copilot Prompt:**
```
Generate a PowerShell script to create an Azure service principal 
for GitHub Actions deployment to Azure Government with least privilege access
```

### 2. Configure GitHub Secrets

Navigate to your GitHub repository → Settings → Secrets and variables → Actions

Add the following secrets:

| Secret Name | Value | Description |
|------------|-------|-------------|
| `AZURE_CREDENTIALS` | JSON output from service principal | Azure credentials for GitHub Actions |
| `AZURE_SUBSCRIPTION_ID` | Your subscription ID | Target subscription |
| `AZURE_RESOURCE_GROUP` | rg-empapp-prod | Resource group name |
| `AZURE_WEBAPP_NAME` | app-empapp-prod | App Service name |
| `SQL_CONNECTION_STRING` | Connection string | SQL connection for migrations |

**Copilot Prompt:**
```
List all the GitHub secrets I need to configure for deploying a .NET 8 
application to Azure Government App Service with SQL Database
```

### 3. Configure Azure App Service for GitHub Actions

```powershell
# Enable deployment from GitHub
az webapp deployment source config `
    --resource-group $resourceGroup `
    --name "app-empapp-prod" `
    --repo-url "https://github.com/your-org/appmigration_demo" `
    --branch "main" `
    --manual-integration

# Get publish profile (alternative to service principal)
az webapp deployment list-publishing-profiles `
    --resource-group $resourceGroup `
    --name "app-empapp-prod" `
    --xml
```

## 📝 GitHub Actions Workflow

### Complete CI/CD Workflow

Create `.github/workflows/azure-deploy.yml`:

```yaml
name: Build and Deploy to Azure Government

on:
  push:
    branches:
      - main
      - develop
    paths:
      - 'src/modernized/**'
      - '.github/workflows/**'
  pull_request:
    branches:
      - main
  workflow_dispatch:

env:
  AZURE_WEBAPP_NAME: app-empapp-prod
  AZURE_WEBAPP_PACKAGE_PATH: './publish'
  DOTNET_VERSION: '8.0.x'

jobs:
  build:
    runs-on: ubuntu-latest
    
    steps:
    - name: Checkout code
      uses: actions/checkout@v4
      
    - name: Setup .NET
      uses: actions/setup-dotnet@v4
      with:
        dotnet-version: ${{ env.DOTNET_VERSION }}
        
    - name: Restore dependencies
      run: dotnet restore src/modernized/ModernWebApp/ModernWebApp.csproj
      
    - name: Build application
      run: dotnet build src/modernized/ModernWebApp/ModernWebApp.csproj --configuration Release --no-restore
      
    - name: Run unit tests
      run: dotnet test src/modernized/ModernWebApp.Tests/ModernWebApp.Tests.csproj --no-restore --verbosity normal --logger "trx;LogFileName=test-results.trx"
      
    - name: Publish test results
      uses: dorny/test-reporter@v1
      if: always()
      with:
        name: Test Results
        path: '**/test-results.trx'
        reporter: dotnet-trx
        
    - name: Publish application
      run: dotnet publish src/modernized/ModernWebApp/ModernWebApp.csproj --configuration Release --output ${{ env.AZURE_WEBAPP_PACKAGE_PATH }}
      
    - name: Upload artifact
      uses: actions/upload-artifact@v4
      with:
        name: webapp
        path: ${{ env.AZURE_WEBAPP_PACKAGE_PATH }}

  security-scan:
    runs-on: ubuntu-latest
    permissions:
      security-events: write
      
    steps:
    - name: Checkout code
      uses: actions/checkout@v4
      
    - name: Initialize CodeQL
      uses: github/codeql-action/init@v3
      with:
        languages: csharp
        
    - name: Setup .NET
      uses: actions/setup-dotnet@v4
      with:
        dotnet-version: ${{ env.DOTNET_VERSION }}
        
    - name: Build for CodeQL
      run: dotnet build src/modernized/ModernWebApp/ModernWebApp.csproj
      
    - name: Perform CodeQL Analysis
      uses: github/codeql-action/analyze@v3

  deploy-staging:
    runs-on: ubuntu-latest
    needs: [build, security-scan]
    if: github.ref == 'refs/heads/develop'
    environment:
      name: staging
      url: https://app-empapp-staging.azurewebsites.us
      
    steps:
    - name: Download artifact
      uses: actions/download-artifact@v4
      with:
        name: webapp
        path: ${{ env.AZURE_WEBAPP_PACKAGE_PATH }}
        
    - name: Login to Azure Government
      uses: azure/login@v1
      with:
        creds: ${{ secrets.AZURE_CREDENTIALS }}
        environment: 'AzureUSGovernment'
        
    - name: Deploy to Azure Web App (Staging)
      uses: azure/webapps-deploy@v2
      with:
        app-name: app-empapp-staging
        package: ${{ env.AZURE_WEBAPP_PACKAGE_PATH }}
        
    - name: Run smoke tests
      run: |
        curl -f https://app-empapp-staging.azurewebsites.us/health || exit 1

  deploy-production:
    runs-on: ubuntu-latest
    needs: [build, security-scan]
    if: github.ref == 'refs/heads/main'
    environment:
      name: production
      url: https://app-empapp-prod.azurewebsites.us
      
    steps:
    - name: Download artifact
      uses: actions/download-artifact@v4
      with:
        name: webapp
        path: ${{ env.AZURE_WEBAPP_PACKAGE_PATH }}
        
    - name: Login to Azure Government
      uses: azure/login@v1
      with:
        creds: ${{ secrets.AZURE_CREDENTIALS }}
        environment: 'AzureUSGovernment'
        
    - name: Deploy to Azure Web App (Production)
      uses: azure/webapps-deploy@v2
      with:
        app-name: ${{ env.AZURE_WEBAPP_NAME }}
        package: ${{ env.AZURE_WEBAPP_PACKAGE_PATH }}
        
    - name: Run smoke tests
      run: |
        curl -f https://app-empapp-prod.azurewebsites.us/health || exit 1
        
    - name: Notify deployment
      run: |
        echo "Deployment to production completed successfully!"
```

**Copilot Prompt:**
```
Create a GitHub Actions workflow for deploying a .NET 8 application to 
Azure Government App Service with separate staging and production environments, 
including security scanning and automated tests
```

## 🔄 Database Migration in CI/CD

### Add EF Core Migrations to Workflow

Create `.github/workflows/db-migration.yml`:

```yaml
name: Database Migration

on:
  workflow_dispatch:
    inputs:
      environment:
        description: 'Target environment'
        required: true
        type: choice
        options:
          - staging
          - production

jobs:
  migrate-database:
    runs-on: ubuntu-latest
    environment: ${{ github.event.inputs.environment }}
    
    steps:
    - name: Checkout code
      uses: actions/checkout@v4
      
    - name: Setup .NET
      uses: actions/setup-dotnet@v4
      with:
        dotnet-version: '8.0.x'
        
    - name: Install EF Core tools
      run: dotnet tool install --global dotnet-ef
      
    - name: Login to Azure Government
      uses: azure/login@v1
      with:
        creds: ${{ secrets.AZURE_CREDENTIALS }}
        environment: 'AzureUSGovernment'
        
    - name: Get SQL connection string from Key Vault
      run: |
        CONNECTION_STRING=$(az keyvault secret show \
          --vault-name kv-empapp-prod \
          --name ConnectionStrings--EmployeeConnection \
          --query value -o tsv)
        echo "::add-mask::$CONNECTION_STRING"
        echo "SQL_CONNECTION=$CONNECTION_STRING" >> $GITHUB_ENV
        
    - name: Run EF Core migrations
      run: |
        dotnet ef database update \
          --project src/modernized/ModernWebApp/ModernWebApp.csproj \
          --connection "${{ env.SQL_CONNECTION }}"
          
    - name: Verify migration
      run: |
        echo "Migration completed successfully for ${{ github.event.inputs.environment }}"
```

## 🧪 Automated Testing Strategy

### Unit Tests

```yaml
# Already included in main workflow
- name: Run unit tests
  run: dotnet test --no-restore --verbosity normal --collect:"XPlat Code Coverage"
  
- name: Upload coverage to Codecov
  uses: codecov/codecov-action@v3
  with:
    files: coverage.cobertura.xml
```

### Integration Tests

Create `.github/workflows/integration-tests.yml`:

```yaml
name: Integration Tests

on:
  pull_request:
    branches: [main, develop]
  workflow_dispatch:

jobs:
  integration-tests:
    runs-on: ubuntu-latest
    
    services:
      sqlserver:
        image: mcr.microsoft.com/mssql/server:2022-latest
        env:
          ACCEPT_EULA: Y
          SA_PASSWORD: YourStrong!Passw0rd
        ports:
          - 1433:1433
        options: >-
          --health-cmd "/opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P YourStrong!Passw0rd -Q 'SELECT 1'"
          --health-interval 10s
          --health-timeout 5s
          --health-retries 5
    
    steps:
    - name: Checkout code
      uses: actions/checkout@v4
      
    - name: Setup .NET
      uses: actions/setup-dotnet@v4
      with:
        dotnet-version: '8.0.x'
        
    - name: Setup database
      run: |
        dotnet ef database update \
          --project src/modernized/ModernWebApp/ModernWebApp.csproj \
          --connection "Server=localhost,1433;Database=EmployeeDB;User Id=sa;Password=YourStrong!Passw0rd;TrustServerCertificate=true"
          
    - name: Run integration tests
      run: dotnet test src/modernized/ModernWebApp.IntegrationTests --verbosity normal
```

## 📊 Monitoring Deployment

### Add Application Insights Release Annotations

```yaml
- name: Create release annotation
  uses: azure/cli@v1
  with:
    inlineScript: |
      az extension add --name application-insights
      az monitor app-insights component create \
        --app app-empapp-prod \
        --resource-group rg-empapp-prod \
        --location usgovvirginia
      
      # Create release annotation
      az rest --method put \
        --uri "https://usgovvirginia.api.applicationinsights.azure.us/v1/apps/${{ secrets.APPINSIGHTS_APP_ID }}/Annotations" \
        --body '{
          "AnnotationName": "Deployment",
          "Category": "Deployment",
          "EventTime": "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'",
          "Properties": {
            "ReleaseName": "${{ github.run_number }}",
            "BuildNumber": "${{ github.sha }}",
            "ReleaseDescription": "Deployed from GitHub Actions"
          }
        }'
```

## 🔒 Security Best Practices

### 1. Dependency Scanning

```yaml
- name: Run dependency scan
  uses: dependency-check/Dependency-Check_Action@main
  with:
    project: 'ModernWebApp'
    path: 'src/modernized'
    format: 'HTML'
    
- name: Upload scan results
  uses: actions/upload-artifact@v4
  with:
    name: dependency-check-report
    path: reports/
```

### 2. Secret Scanning

```yaml
- name: TruffleHog Secret Scan
  uses: trufflesecurity/trufflehog@main
  with:
    path: ./
    base: ${{ github.event.repository.default_branch }}
    head: HEAD
```

## 🎯 Deployment Strategies

### Blue-Green Deployment

```powershell
# Create a deployment slot
az webapp deployment slot create `
    --resource-group $resourceGroup `
    --name "app-empapp-prod" `
    --slot "staging"

# Deploy to staging slot (via GitHub Actions)
# Then swap when ready
az webapp deployment slot swap `
    --resource-group $resourceGroup `
    --name "app-empapp-prod" `
    --slot "staging" `
    --target-slot "production"
```

### Canary Deployment

```yaml
- name: Deploy to 10% of instances
  uses: azure/webapps-deploy@v2
  with:
    app-name: ${{ env.AZURE_WEBAPP_NAME }}
    package: ${{ env.AZURE_WEBAPP_PACKAGE_PATH }}
    slot-name: canary
    
- name: Monitor metrics
  run: |
    # Wait and monitor error rates
    sleep 300
    
- name: Complete rollout if successful
  run: |
    az webapp deployment slot swap \
      --resource-group ${{ secrets.AZURE_RESOURCE_GROUP }} \
      --name ${{ env.AZURE_WEBAPP_NAME }} \
      --slot canary
```

## 📋 Deployment Checklist

### Pre-Deployment
- [ ] All tests passing in CI pipeline
- [ ] Code review completed
- [ ] Security scan passed (no high/critical issues)
- [ ] Database migration scripts reviewed
- [ ] Staging deployment successful
- [ ] Smoke tests passed on staging

### During Deployment
- [ ] Notify stakeholders of deployment window
- [ ] Backup current production database
- [ ] Deploy database migrations (if any)
- [ ] Deploy application code
- [ ] Verify health check endpoints
- [ ] Run smoke tests

### Post-Deployment
- [ ] Verify all features working
- [ ] Check Application Insights for errors
- [ ] Monitor performance metrics
- [ ] Verify database connectivity
- [ ] Update documentation
- [ ] Notify stakeholders of completion

## 🔄 Rollback Procedures

### Automated Rollback

```yaml
- name: Rollback on failure
  if: failure()
  run: |
    # Get previous deployment
    PREVIOUS_DEPLOYMENT=$(az webapp deployment list \
      --resource-group ${{ secrets.AZURE_RESOURCE_GROUP }} \
      --name ${{ env.AZURE_WEBAPP_NAME }} \
      --query "[1].id" -o tsv)
    
    # Restore previous deployment
    az webapp deployment slot swap \
      --resource-group ${{ secrets.AZURE_RESOURCE_GROUP }} \
      --name ${{ env.AZURE_WEBAPP_NAME }} \
      --slot production \
      --action swap
```

### Manual Rollback

```powershell
# List deployments
az webapp deployment list `
    --resource-group $resourceGroup `
    --name "app-empapp-prod"

# Rollback to specific deployment
az webapp deployment source delete `
    --resource-group $resourceGroup `
    --name "app-empapp-prod" `
    --slot production

# Redeploy previous version
# Use the artifact from previous GitHub Actions run
```

## 📈 Performance Monitoring

### Add Performance Tests

```yaml
name: Performance Tests

on:
  schedule:
    - cron: '0 0 * * *'  # Daily
  workflow_dispatch:

jobs:
  load-test:
    runs-on: ubuntu-latest
    
    steps:
    - name: Run load tests with k6
      uses: grafana/k6-action@v0.3.0
      with:
        filename: tests/load-test.js
        cloud: true
        token: ${{ secrets.K6_CLOUD_TOKEN }}
```

## 🛠️ Using GitHub Copilot for CI/CD

### Effective Prompts

```
1. "Create a GitHub Actions workflow for deploying .NET 8 to Azure Government 
    with manual approval for production"

2. "Add database migration step to GitHub Actions workflow using EF Core"

3. "Generate integration tests that run in GitHub Actions with SQL Server container"

4. "Create a rollback workflow for Azure App Service deployment"

5. "Add security scanning (SAST/DAST) to GitHub Actions pipeline"
```

## 🎯 Success Metrics

Track these metrics in Application Insights:

- Deployment frequency
- Lead time for changes
- Mean time to recovery (MTTR)
- Change failure rate
- Application performance (response times)
- Error rates
- Availability

## 📚 Additional Resources

- [GitHub Actions for Azure Government](https://docs.github.com/actions/deployment/deploying-to-azure)
- [Azure App Service Deployment Best Practices](https://docs.microsoft.com/azure/app-service/deploy-best-practices)
- [EF Core Migrations in Production](https://docs.microsoft.com/ef/core/managing-schemas/migrations/)
- [GitHub Advanced Security (GHAS)](https://docs.github.com/code-security)

---

**Next Steps:**
1. Implement the GitHub Actions workflow
2. Test deployment to staging
3. Configure approval gates
4. Deploy to production
5. Monitor and optimize

