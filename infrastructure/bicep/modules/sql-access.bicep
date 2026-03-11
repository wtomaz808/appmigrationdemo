// ============================================================================
// SQL Database Access for Managed Identity Module
// Note: This requires Azure AD authentication to be configured on SQL Server
// ============================================================================

param serverName string
param databaseName string
param appServicePrincipalId string
param appServiceName string

// ============================================================================
// Reference existing SQL Server
// ============================================================================

resource sqlServer 'Microsoft.Sql/servers@2023-05-01-preview' existing = {
  name: serverName
}

resource sqlDatabase 'Microsoft.Sql/servers/databases@2023-05-01-preview' existing = {
  parent: sqlServer
  name: databaseName
}

// ============================================================================
// Note on SQL Access Configuration
// ============================================================================

// Azure Bicep cannot directly create SQL users or grant permissions
// This must be done via:
// 1. Azure CLI deployment script resource, OR
// 2. Post-deployment script using sqlcmd

// Example post-deployment SQL script:
/*
CREATE USER [app-empapp-prod] FROM EXTERNAL PROVIDER;
ALTER ROLE db_datareader ADD MEMBER [app-empapp-prod];
ALTER ROLE db_datawriter ADD MEMBER [app-empapp-prod];
ALTER ROLE db_ddladmin ADD MEMBER [app-empapp-prod];
GO
*/

// ============================================================================
// Deployment Script Resource (Alternative approach)
// ============================================================================

// Uncomment to use deployment script for automatic user creation
/*
resource sqlUserDeploymentScript 'Microsoft.Resources/deploymentScripts@2020-10-01' = {
  name: 'createSqlUser'
  location: resourceGroup().location
  kind: 'AzurePowerShell'
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '<managed-identity-resource-id>': {}
    }
  }
  properties: {
    azPowerShellVersion: '9.0'
    scriptContent: '''
      # SQL script to create user and grant permissions
      $sqlScript = @"
      CREATE USER [$env:APP_NAME] FROM EXTERNAL PROVIDER;
      ALTER ROLE db_datareader ADD MEMBER [$env:APP_NAME];
      ALTER ROLE db_datawriter ADD MEMBER [$env:APP_NAME];
      ALTER ROLE db_ddladmin ADD MEMBER [$env:APP_NAME];
      "@
      
      # Execute SQL script using Azure AD authentication
      # Implementation details omitted for brevity
    '''
    environmentVariables: [
      {
        name: 'APP_NAME'
        value: appServiceName
      }
      {
        name: 'SQL_SERVER'
        value: sqlServer.properties.fullyQualifiedDomainName
      }
      {
        name: 'DATABASE_NAME'
        value: databaseName
      }
    ]
    retentionInterval: 'PT1H'
  }
}
*/

// ============================================================================
// Outputs
// ============================================================================

output message string = 'SQL access must be configured post-deployment using the provided script'
output appServicePrincipalId string = appServicePrincipalId
output appServiceName string = appServiceName
