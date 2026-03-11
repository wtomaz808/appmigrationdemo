// ============================================================================
// Key Vault Access Policy Module
// ============================================================================

param keyVaultName string
param principalId string

// ============================================================================
// Grant Secrets Access
// ============================================================================

resource keyVault 'Microsoft.KeyVault/vaults@2023-02-01' existing = {
  name: keyVaultName
}

resource accessPolicy 'Microsoft.KeyVault/vaults/accessPolicies@2023-02-01' = {
  parent: keyVault
  name: 'add'
  properties: {
    accessPolicies: [
      {
        tenantId: subscription().tenantId
        objectId: principalId
        permissions: {
          secrets: [
            'get'
            'list'
          ]
        }
      }
    ]
  }
}

// ============================================================================
// Outputs
// ============================================================================

output accessPolicyId string = accessPolicy.id
