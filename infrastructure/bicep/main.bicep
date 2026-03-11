// ============================================================================
// Main Bicep Template for Employee Management System
// Target: Azure Government Cloud
// ============================================================================

targetScope = 'resourceGroup'

@description('The Azure region where resources will be deployed')
param location string = resourceGroup().location

@description('Environment name (dev, staging, production)')
@allowed([
  'dev'
  'staging'
  'production'
])
param environment string = 'production'

@description('Application name prefix')
param appName string = 'empapp'

@description('SQL Server administrator username')
@secure()
param sqlAdminUsername string

@description('SQL Server administrator password')
@secure()
param sqlAdminPassword string

@description('Tags to apply to all resources')
param tags object = {
  Application: 'EmployeeManagement'
  Environment: environment
  ManagedBy: 'Bicep'
  CostCenter: 'IT'
}

// ============================================================================
// Variables
// ============================================================================

var uniqueSuffix = uniqueString(resourceGroup().id)
var appServicePlanName = 'plan-${appName}-${environment}'
var webAppName = 'app-${appName}-${environment}-${uniqueSuffix}'
var sqlServerName = 'sql-${appName}-${environment}-${uniqueSuffix}'
var sqlDatabaseName = 'EmployeeDB'
var keyVaultName = 'kv-${appName}-${take(uniqueSuffix, 6)}'
var appInsightsName = 'appi-${appName}-${environment}'
var logAnalyticsName = 'log-${appName}-${environment}'

// ============================================================================
// Module Deployments
// ============================================================================

// Log Analytics Workspace
module logAnalytics 'modules/log-analytics.bicep' = {
  name: 'logAnalyticsDeploy'
  params: {
    name: logAnalyticsName
    location: location
    tags: tags
  }
}

// Application Insights
module appInsights 'modules/app-insights.bicep' = {
  name: 'appInsightsDeploy'
  params: {
    name: appInsightsName
    location: location
    tags: tags
    workspaceResourceId: logAnalytics.outputs.workspaceId
  }
}

// Key Vault
module keyVault 'modules/key-vault.bicep' = {
  name: 'keyVaultDeploy'
  params: {
    name: keyVaultName
    location: location
    tags: tags
    tenantId: subscription().tenantId
  }
}

// SQL Server and Database
module sql 'modules/sql-server.bicep' = {
  name: 'sqlDeploy'
  params: {
    serverName: sqlServerName
    databaseName: sqlDatabaseName
    location: location
    tags: tags
    administratorLogin: sqlAdminUsername
    administratorLoginPassword: sqlAdminPassword
    environment: environment
  }
}

// App Service Plan and Web App
module appService 'modules/app-service.bicep' = {
  name: 'appServiceDeploy'
  params: {
    planName: appServicePlanName
    webAppName: webAppName
    location: location
    tags: tags
    environment: environment
    appInsightsConnectionString: appInsights.outputs.connectionString
    keyVaultName: keyVault.outputs.name
  }
}

// ============================================================================
// Store Secrets in Key Vault
// ============================================================================

// SQL Connection String Secret
resource sqlConnectionStringSecret 'Microsoft.KeyVault/vaults/secrets@2023-02-01' = {
  name: '${keyVault.outputs.name}/ConnectionStrings--EmployeeConnection'
  properties: {
    value: 'Server=tcp:${sql.outputs.serverFqdn},1433;Initial Catalog=${sqlDatabaseName};Authentication=Active Directory Managed Identity;Encrypt=True;'
  }
}

// Application Insights Connection String
resource appInsightsConnectionStringSecret 'Microsoft.KeyVault/vaults/secrets@2023-02-01' = {
  name: '${keyVault.outputs.name}/ApplicationInsights--ConnectionString'
  properties: {
    value: appInsights.outputs.connectionString
  }
}

// Grant App Service access to Key Vault
module keyVaultAccess 'modules/key-vault-access.bicep' = {
  name: 'keyVaultAccessDeploy'
  params: {
    keyVaultName: keyVault.outputs.name
    principalId: appService.outputs.managedIdentityPrincipalId
  }
  dependsOn: [
    appService
    keyVault
  ]
}

// Grant App Service access to SQL Database
module sqlAccess 'modules/sql-access.bicep' = {
  name: 'sqlAccessDeploy'
  params: {
    serverName: sql.outputs.serverName
    databaseName: sql.outputs.databaseName
    appServicePrincipalId: appService.outputs.managedIdentityPrincipalId
    appServiceName: appService.outputs.webAppName
  }
  dependsOn: [
    sql
    appService
  ]
}

// ============================================================================
// Outputs
// ============================================================================

output webAppUrl string = appService.outputs.webAppDefaultHostName
output webAppName string = appService.outputs.webAppName
output sqlServerFqdn string = sql.outputs.serverFqdn
output keyVaultUrl string = keyVault.outputs.vaultUri
output appInsightsInstrumentationKey string = appInsights.outputs.instrumentationKey
output resourceGroupName string = resourceGroup().name
