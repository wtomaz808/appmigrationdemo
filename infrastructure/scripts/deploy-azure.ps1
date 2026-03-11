# ============================================================================
# Azure Government Deployment Script
# Employee Management System Infrastructure
# ============================================================================

param(
    [Parameter(Mandatory=$true)]
    [ValidateSet('dev', 'staging', 'production')]
    [string]$Environment,
    
    [Parameter(Mandatory=$false)]
    [string]$Location = 'usgovvirginia',
    
    [Parameter(Mandatory=$false)]
    [string]$AppName = 'empapp',
    
    [Parameter(Mandatory=$false)]
    [switch]$WhatIf
)

# ============================================================================
# Configuration
# ============================================================================

$ErrorActionPreference = 'Stop'
$resourceGroupName = "rg-$AppName-$Environment"

Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host " Azure Government Deployment" -ForegroundColor Cyan
Write-Host " Environment: $Environment" -ForegroundColor Cyan
Write-Host " Location: $Location" -ForegroundColor Cyan
Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host ""

# ============================================================================
# Verify Azure CLI and Set Cloud
# ============================================================================

Write-Host "1. Verifying Azure CLI installation..." -ForegroundColor Yellow

try {
    $azVersion = az version --output json | ConvertFrom-Json
    Write-Host "   ✓ Azure CLI version: $($azVersion.'azure-cli')" -ForegroundColor Green
} catch {
    Write-Error "Azure CLI is not installed. Please install from https://aka.ms/installazurecliwindows"
    exit 1
}

# ============================================================================
# Configure Azure Government Cloud
# ============================================================================

Write-Host "2. Configuring Azure Government cloud..." -ForegroundColor Yellow

az cloud set --name AzureUSGovernment
$cloudInfo = az cloud show --output json | ConvertFrom-Json

if ($cloudInfo.name -eq 'AzureUSGovernment') {
    Write-Host "   ✓ Connected to Azure Government Cloud" -ForegroundColor Green
} else {
    Write-Error "Failed to set Azure Government cloud"
    exit 1
}

# ============================================================================
# Login to Azure
# ============================================================================

Write-Host "3. Checking Azure login status..." -ForegroundColor Yellow

$account = az account show --output json 2>$null | ConvertFrom-Json

if (-not $account) {
    Write-Host "   Please login to Azure Government..." -ForegroundColor Yellow
    az login
    $account = az account show --output json | ConvertFrom-Json
}

Write-Host "   ✓ Logged in as: $($account.user.name)" -ForegroundColor Green
Write-Host "   ✓ Subscription: $($account.name)" -ForegroundColor Green

# ============================================================================
# Get SQL Admin Credentials
# ============================================================================

Write-Host "4. SQL Server configuration..." -ForegroundColor Yellow

$sqlAdminUsername = Read-Host "   Enter SQL Server admin username" 

$securePassword = Read-Host "   Enter SQL Server admin password" -AsSecureString
$BSTR = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($securePassword)
$sqlAdminPassword = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($BSTR)

if ([string]::IsNullOrWhiteSpace($sqlAdminUsername) -or [string]::IsNullOrWhiteSpace($sqlAdminPassword)) {
    Write-Error "SQL admin credentials are required"
    exit 1
}

Write-Host "   ✓ SQL credentials captured" -ForegroundColor Green

# ============================================================================
# Create Resource Group
# ============================================================================

Write-Host "5. Creating resource group..." -ForegroundColor Yellow

$rgExists = az group exists --name $resourceGroupName

if ($rgExists -eq 'true') {
    Write-Host "   Resource group '$resourceGroupName' already exists" -ForegroundColor Yellow
} else {
    az group create `
        --name $resourceGroupName `
        --location $Location `
        --tags Environment=$Environment Application=EmployeeManagement ManagedBy=Bicep
    
    Write-Host "   ✓ Resource group created: $resourceGroupName" -ForegroundColor Green
}

# ============================================================================
# Deploy Bicep Template
# ============================================================================

Write-Host "6. Deploying infrastructure..." -ForegroundColor Yellow
Write-Host "   This may take 10-15 minutes..." -ForegroundColor Yellow

$deploymentName = "empapp-deploy-$(Get-Date -Format 'yyyyMMddHHmmss')"
$templateFile = Join-Path $PSScriptRoot "main.bicep"

$deployParams = @{
    resourceGroup = $resourceGroupName
    name = $deploymentName
    templateFile = $templateFile
    parameters = @(
        "location=$Location",
        "environment=$Environment",
        "appName=$AppName",
        "sqlAdminUsername=$sqlAdminUsername",
        "sqlAdminPassword=$sqlAdminPassword"
    )
}

if ($WhatIf) {
    Write-Host "   Running in WHAT-IF mode..." -ForegroundColor Yellow
    $deployParams.Add('whatIf', $true)
}

try {
    $deployment = az deployment group create `
        --resource-group $deployParams.resourceGroup `
        --name $deployParams.name `
        --template-file $deployParams.templateFile `
        --parameters $deployParams.parameters `
        --output json | ConvertFrom-Json
    
    if ($deployment.properties.provisioningState -eq 'Succeeded') {
        Write-Host "   ✓ Infrastructure deployed successfully!" -ForegroundColor Green
    } else {
        Write-Warning "Deployment completed with state: $($deployment.properties.provisioningState)"
    }
} catch {
    Write-Error "Deployment failed: $_"
    exit 1
}

# ============================================================================
# Display Outputs
# ============================================================================

if (-not $WhatIf) {
    Write-Host ""
    Write-Host "============================================================================" -ForegroundColor Cyan
    Write-Host " Deployment Outputs" -ForegroundColor Cyan
    Write-Host "============================================================================" -ForegroundColor Cyan
    
    $outputs = $deployment.properties.outputs
    
    Write-Host "Web App URL:            https://$($outputs.webAppUrl.value)" -ForegroundColor White
    Write-Host "Web App Name:           $($outputs.webAppName.value)" -ForegroundColor White
    Write-Host "SQL Server FQDN:        $($outputs.sqlServerFqdn.value)" -ForegroundColor White
    Write-Host "Key Vault URL:          $($outputs.keyVaultUrl.value)" -ForegroundColor White
    Write-Host "App Insights Key:       $($outputs.appInsightsInstrumentationKey.value)" -ForegroundColor White
    Write-Host ""
    
    # ============================================================================
    # Post-Deployment Steps
    # ============================================================================
    
    Write-Host "============================================================================" -ForegroundColor Cyan
    Write-Host " Post-Deployment Steps" -ForegroundColor Cyan
    Write-Host "============================================================================" -ForegroundColor Cyan
    
    Write-Host "1. Configure Azure AD authentication for SQL Server:" -ForegroundColor Yellow
    Write-Host "   az sql server ad-admin create \" -ForegroundColor Gray
    Write-Host "     --resource-group $resourceGroupName \" -ForegroundColor Gray
    Write-Host "     --server-name <sql-server-name> \" -ForegroundColor Gray
    Write-Host "     --display-name <admin-name> \" -ForegroundColor Gray
    Write-Host "     --object-id <object-id>" -ForegroundColor Gray
    Write-Host ""
    
    Write-Host "2. Grant managed identity access to SQL Database" -ForegroundColor Yellow
    Write-Host "   Run: infrastructure\scripts\configure-sql-access.ps1" -ForegroundColor Gray
    Write-Host ""
    
    Write-Host "3. Deploy application code:" -ForegroundColor Yellow
    Write-Host "   az webapp deploy \" -ForegroundColor Gray
    Write-Host "     --resource-group $resourceGroupName \" -ForegroundColor Gray
    Write-Host "     --name $($outputs.webAppName.value) \" -ForegroundColor Gray
    Write-Host "     --src-path <path-to-zip>" -ForegroundColor Gray
    Write-Host ""
    
    Write-Host "4. Run database migrations:" -ForegroundColor Yellow
    Write-Host "   dotnet ef database update --connection <connection-string>" -ForegroundColor Gray
    Write-Host ""
    
    Write-Host "============================================================================" -ForegroundColor Cyan
    Write-Host " Deployment Complete!" -ForegroundColor Green
    Write-Host "============================================================================" -ForegroundColor Cyan
}

# ============================================================================
# Save deployment info
# ============================================================================

if (-not $WhatIf) {
    $deploymentInfo = @{
        Timestamp = Get-Date -Format 'o'
        Environment = $Environment
        ResourceGroup = $resourceGroupName
        Location = $Location
        WebAppUrl = "https://$($outputs.webAppUrl.value)"
        WebAppName = $outputs.webAppName.value
        SqlServerFqdn = $outputs.sqlServerFqdn.value
        KeyVaultUrl = $outputs.keyVaultUrl.value
    }
    
    $deploymentInfoPath = Join-Path $PSScriptRoot "deployment-$Environment.json"
    $deploymentInfo | ConvertTo-Json | Set-Content $deploymentInfoPath
    
    Write-Host "Deployment info saved to: $deploymentInfoPath" -ForegroundColor Gray
}
