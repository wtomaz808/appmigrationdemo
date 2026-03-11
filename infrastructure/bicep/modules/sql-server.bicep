// ============================================================================
// SQL Server and Database Module
// ============================================================================

param serverName string
param databaseName string
param location string
param tags object
@secure()
param administratorLogin string
@secure()
param administratorLoginPassword string
param environment string

// ============================================================================
// SQL Server
// ============================================================================

resource sqlServer 'Microsoft.Sql/servers@2023-05-01-preview' = {
  name: serverName
  location: location
  tags: tags
  properties: {
    administratorLogin: administratorLogin
    administratorLoginPassword: administratorLoginPassword
    version: '12.0'
    minimalTlsVersion: '1.2'
    publicNetworkAccess: 'Enabled' // Change to 'Disabled' with Private Endpoint
  }
}

// ============================================================================
// Firewall Rules
// ============================================================================

// Allow Azure services to access server
resource allowAzureServices 'Microsoft.Sql/servers/firewallRules@2023-05-01-preview' = {
  parent: sqlServer
  name: 'AllowAllWindowsAzureIps'
  properties: {
    startIpAddress: '0.0.0.0'
    endIpAddress: '0.0.0.0'
  }
}

// ============================================================================
// SQL Database
// ============================================================================

var skuMap = {
  dev: {
    name: 'Basic'
    tier: 'Basic'
    capacity: 5
  }
  staging: {
    name: 'S0'
    tier: 'Standard'
    capacity: 10
  }
  production: {
    name: 'S1'
    tier: 'Standard'
    capacity: 20
  }
}

resource sqlDatabase 'Microsoft.Sql/servers/databases@2023-05-01-preview' = {
  parent: sqlServer
  name: databaseName
  location: location
  tags: tags
  sku: skuMap[environment]
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    maxSizeBytes: 2147483648 // 2 GB
    catalogCollation: 'SQL_Latin1_General_CP1_CI_AS'
    zoneRedundant: environment == 'production'
    readScale: 'Disabled'
    requestedBackupStorageRedundancy: 'Geo'
  }
}

// ============================================================================
// Advanced Threat Protection
// ============================================================================

resource threatProtection 'Microsoft.Sql/servers/securityAlertPolicies@2023-05-01-preview' = {
  parent: sqlServer
  name: 'Default'
  properties: {
    state: 'Enabled'
    emailAddresses: []
    emailAccountAdmins: true
    retentionDays: environment == 'production' ? 90 : 30
  }
}

// ============================================================================
// Auditing Settings
// ============================================================================

resource auditingSettings 'Microsoft.Sql/servers/auditingSettings@2023-05-01-preview' = {
  parent: sqlServer
  name: 'default'
  properties: {
    state: 'Enabled'
    retentionDays: environment == 'production' ? 90 : 30
    isAzureMonitorTargetEnabled: true
  }
}

// ============================================================================
// Azure AD Authentication (requires separate configuration)
// ============================================================================

// Note: Azure AD admin setup should be done post-deployment via CLI/PowerShell
// Example:
// az sql server ad-admin create --resource-group <rg> --server-name <server> 
//   --display-name <admin-name> --object-id <object-id>

// ============================================================================
// Transparent Data Encryption (Enabled by default)
// ============================================================================

resource tde 'Microsoft.Sql/servers/databases/transparentDataEncryption@2023-05-01-preview' = {
  parent: sqlDatabase
  name: 'current'
  properties: {
    state: 'Enabled'
  }
}

// ============================================================================
// Outputs
// ============================================================================

output serverName string = sqlServer.name
output serverFqdn string = sqlServer.properties.fullyQualifiedDomainName
output databaseName string = sqlDatabase.name
output serverId string = sqlServer.id
