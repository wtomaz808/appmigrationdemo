// ============================================================================
// Azure Key Vault Module
// ============================================================================

param name string
param location string
param tags object
param tenantId string

// ============================================================================
// Key Vault
// ============================================================================

resource keyVault 'Microsoft.KeyVault/vaults@2023-02-01' = {
  name: name
  location: location
  tags: tags
  properties: {
    sku: {
      family: 'A'
      name: 'standard'
    }
    tenantId: tenantId
    enabledForDeployment: false
    enabledForDiskEncryption: false
    enabledForTemplateDeployment: true
    enableSoftDelete: true
    softDeleteRetentionInDays: 90
    enableRbacAuthorization: false // Using access policies
    enablePurgeProtection: true
    publicNetworkAccess: 'Enabled' // Change to 'Disabled' with Private Endpoint
    networkAcls: {
      bypass: 'AzureServices'
      defaultAction: 'Allow' // Change to 'Deny' with specific IP rules
      ipRules: []
      virtualNetworkRules: []
    }
    accessPolicies: [] // Will be added via separate module
  }
}

// ============================================================================
// Diagnostic Settings
// ============================================================================

resource keyVaultDiagnostics 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  name: '${name}-diagnostics'
  scope: keyVault
  properties: {
    logs: [
      {
        category: 'AuditEvent'
        enabled: true
        retentionPolicy: {
          enabled: true
          days: 90
        }
      }
    ]
    metrics: [
      {
        category: 'AllMetrics'
        enabled: true
        retentionPolicy: {
          enabled: true
          days: 90
        }
      }
    ]
  }
}

// ============================================================================
// Outputs
// ============================================================================

output name string = keyVault.name
output vaultUri string = keyVault.properties.vaultUri
output keyVaultId string = keyVault.id
