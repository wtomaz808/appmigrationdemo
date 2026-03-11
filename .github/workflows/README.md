# GitHub Actions Workflows

This directory contains CI/CD workflows for automated deployment to Azure Government.

## Workflows

### 1. `azure-deploy.yml` - Build and Deploy

**Purpose**: Automatically build, test, and deploy the modernized application to Azure Government.

**Triggers**:
- Push to `main` branch → Deploy to Production
- Push to `develop` branch → Deploy to Staging  
- Pull request to `main` → Build and test only
- Manual trigger → Choose environment

**Jobs**:
1. **Build and Test**: Compile .NET 8 application, run tests, publish artifacts
2. **Security Scan**: Run CodeQL analysis for security vulnerabilities
3. **Deploy to Staging**: Deploy to staging environment (from develop branch)
4. **Deploy to Production**: Deploy to production environment (from main branch)

**Features**:
- ✅ Azure Government cloud integration (.azurewebsites.us domains)
- ✅ Environment-based deployments with approvals
- ✅ Automated health checks and smoke tests
- ✅ CodeQL security scanning
- ✅ Artifact retention for rollback capability

### 2. `database-migration.yml` - Database Migration

**Purpose**: Run database schema migrations and data seeding operations.

**Triggers**:
- Manual trigger only (workflow_dispatch)

**Migration Types**:
1. **update-schema**: Apply EF Core migrations to update database schema
2. **rollback**: Revert to previous migration (emergency use)
3. **seed-data**: Load sample data from SQL scripts

**Features**:
- ✅ Environment selection (staging/production)
- ✅ Automatic backup before production migrations
- ✅ Idempotent migration scripts
- ✅ Connection string retrieval from Key Vault
- ✅ Schema verification after migration

## Configuration Requirements

### Repository Secrets

Set these secrets in your GitHub repository (`Settings > Secrets and variables > Actions`):

#### Staging Environment
```
AZURE_CREDENTIALS_STAGING
{
  "clientId": "<service-principal-client-id>",
  "clientSecret": "<service-principal-secret>",
  "subscriptionId": "<azure-subscription-id>",
  "tenantId": "<azure-tenant-id>"
}

AZURE_SQL_ADMIN_USER_STAGING - SQL Server admin username
AZURE_SQL_ADMIN_PASSWORD_STAGING - SQL Server admin password
```

#### Production Environment
```
AZURE_CREDENTIALS_PROD
{
  "clientId": "<service-principal-client-id>",
  "clientSecret": "<service-principal-secret>",
  "subscriptionId": "<azure-subscription-id>",
  "tenantId": "<azure-tenant-id>"
}

AZURE_SQL_ADMIN_USER_PROD - SQL Server admin username
AZURE_SQL_ADMIN_PASSWORD_PROD - SQL Server admin password
```

### Repository Variables

Set these variables in your GitHub repository (`Settings > Secrets and variables > Actions > Variables`):

#### Staging Environment
```
AZURE_WEBAPP_NAME_STAGING - App Service name (e.g., employeeapp-staging)
AZURE_KEYVAULT_NAME_STAGING - Key Vault name (e.g., kv-employeeapp-stg)
AZURE_SQL_SERVER_STAGING - SQL Server name (e.g., sql-employeeapp-stg)
AZURE_SQL_DATABASE_STAGING - Database name (e.g., EmployeeDB)
```

#### Production Environment
```
AZURE_WEBAPP_NAME_PROD - App Service name (e.g., employeeapp-prod)
AZURE_KEYVAULT_NAME_PROD - Key Vault name (e.g., kv-employeeapp-prd)
AZURE_SQL_SERVER_PROD - SQL Server name (e.g., sql-employeeapp-prd)
AZURE_SQL_DATABASE_PROD - Database name (e.g., EmployeeDB)
```

### Environment Protection Rules

Configure environment protection in `Settings > Environments`:

**Staging Environment**:
- No required reviewers
- No wait timer
- Allow administrators to bypass protection

**Production Environment**:
- ✅ Required reviewers: 1-2 team members
- ✅ Wait timer: 0 minutes (or set delay for change windows)
- ✅ Restrict deployments to: `main` branch only
- ✅ Environment secrets: Production secrets scope

## Creating Azure Service Principal

For Azure Government authentication, create a service principal:

```powershell
# Set Azure Government cloud
az cloud set --name AzureUSGovernment
az login

# Create service principal with Contributor role
$subscriptionId = "<your-subscription-id>"
$appName = "sp-employeeapp-github-actions"

az ad sp create-for-rbac `
  --name $appName `
  --role Contributor `
  --scopes /subscriptions/$subscriptionId `
  --sdk-auth
```

Copy the JSON output and save it as the `AZURE_CREDENTIALS_*` secrets.

## Usage Examples

### Deploying to Staging

```bash
# Push to develop branch triggers automatic staging deployment
git checkout develop
git push origin develop
```

### Deploying to Production

```bash
# Push to main branch triggers automatic production deployment
# (requires approval if protection rules are configured)
git checkout main
git merge develop
git push origin main
```

### Manual Deployment

1. Go to **Actions** tab in GitHub
2. Select **Build and Deploy to Azure Government** workflow
3. Click **Run workflow**
4. Choose environment: `staging` or `production`
5. Click **Run workflow** button

### Running Database Migrations

1. Go to **Actions** tab in GitHub
2. Select **Database Migration** workflow
3. Click **Run workflow**
4. Select:
   - **Environment**: `staging` or `production`
   - **Migration type**: `update-schema`, `rollback`, or `seed-data`
5. Click **Run workflow** button

### Monitoring Deployments

- **Real-time logs**: Click on running workflow in Actions tab
- **Health checks**: Workflows automatically verify application health
- **Application Insights**: Check Azure portal for post-deployment metrics
- **Rollback**: Download previous artifact and redeploy if needed

## Workflow Diagram

```mermaid
graph TD
    A[Push to Repository] -->|main branch| B[Build Job]
    A -->|develop branch| B
    A -->|PR to main| B
    B --> C[Security Scan]
    C --> D{Which Branch?}
    D -->|develop| E[Deploy to Staging]
    D -->|main| F[Deploy to Production]
    F --> G{Approval Required}
    G -->|Approved| H[Production Deployment]
    H --> I[Smoke Tests]
    E --> J[Staging Smoke Tests]
    I -->|Failed| K[Rollback]
    J -->|Failed| K
    I -->|Passed| L[Success]
    J -->|Passed| L
```

## Troubleshooting

### Common Issues

**Issue**: "Authentication failed" error
- **Solution**: Verify Azure credentials are correct and service principal has necessary permissions
- Check Azure Government cloud environment is set correctly

**Issue**: "Resource not found" errors during deployment
- **Solution**: Ensure repository variables match actual Azure resource names
- Verify resources were created with correct names in Azure Government

**Issue**: Database migration fails
- **Solution**: Check connection string in Key Vault
- Verify managed identity has db_owner role on database
- Review migration script for syntax errors

**Issue**: Health check fails after deployment
- **Solution**: Check App Service logs in Azure portal
- Verify application settings are configured correctly
- Ensure database connection string is accessible from Key Vault

### Enable Debug Logging

Add these secrets for verbose logging:

```
ACTIONS_STEP_DEBUG = true
ACTIONS_RUNNER_DEBUG = true
```

## Security Best Practices

1. **Never commit secrets** to the repository
2. **Use environment protection** for production deployments
3. **Require pull request reviews** before merging to main
4. **Enable CodeQL scanning** for security vulnerabilities
5. **Rotate service principal credentials** regularly
6. **Use managed identities** where possible (App Service → SQL, Key Vault)
7. **Audit deployment logs** for suspicious activity
8. **Limit service principal permissions** to minimum required

## Next Steps

1. Configure GitHub repository secrets and variables
2. Create Azure service principal for GitHub Actions
3. Set up environment protection rules
4. Test staging deployment
5. Configure required reviewers for production
6. Monitor first production deployment
7. Set up alerts in Application Insights for deployment failures

## References

- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [Azure Login Action](https://github.com/Azure/login)
- [Azure WebApp Deploy Action](https://github.com/Azure/webapps-deploy)
- [Azure Government Documentation](https://docs.microsoft.com/en-us/azure/azure-government/)
- [EF Core Migrations](https://docs.microsoft.com/en-us/ef/core/managing-schemas/migrations/)
