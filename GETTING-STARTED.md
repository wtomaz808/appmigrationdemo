# Getting Started with the Modernization Workshop

This guide will get you up and running with the **legacy application** within 10 minutes, ready for the modernization workshop.

## Prerequisites Checklist

Before starting, ensure you have:

- [ ] **Docker Desktop** installed and running (for SQL Server)
- [ ] **Visual Studio 2022** or **Visual Studio Code** with C# extension
- [ ] **.NET 8 SDK** installed ([Download](https://dotnet.microsoft.com/download))
- [ ] **.NET Framework 4.6.1 Developer Pack** (for legacy app) ([Download](https://dotnet.microsoft.com/download/dotnet-framework/net461))
- [ ] **Azure Government Subscription** (for deployment phase)
- [ ] **Azure CLI** configured for Azure Government (for deployment)
- [ ] **Git** configured
- [ ] **GitHub account** (for CI/CD)

## Quick Start (10 Minutes)

### Step 1: Start the Database (2 minutes)

```powershell
# Start SQL Server container
docker run -e "ACCEPT_EULA=Y" -e "MSSQL_SA_PASSWORD=YourStrong!Passw0rd" `
  -p 1433:1433 --name sql-server-demo `
  -d mcr.microsoft.com/mssql/server:2022-latest

# Wait for SQL Server to start
Start-Sleep -Seconds 10

# Initialize the database
Get-Content src/legacy/Database/InitialSchema.sql | `
  docker exec -i sql-server-demo /opt/mssql-tools18/bin/sqlcmd `
  -S localhost -U sa -P "YourStrong!Passw0rd" -C
```

✅ **Expected Result**: Database created with 10 employees and 5 departments

### Step 2: Open the Legacy Application (3 minutes)

```powershell
# Open in Visual Studio
start src/legacy/LegacyWebApp/LegacyWebApp.csproj

# Or open in VS Code
code src/legacy/LegacyWebApp
```

### Step 3: Run the Legacy App (5 minutes)

**Option A: Visual Studio**
1. Press F5 or click "IIS Express"
2. Application opens in browser at `http://localhost:xxxxx`

**Option B: VS Code (requires IIS Express)**
1. Install IIS Express
2. Use task runner or command line

### Step 4: Explore the Legacy App

Once running, explore these pages:
- **Home** (`/`) - Dashboard with statistics
- **Employees** (`/Employees`) - Full CRUD operations
- **About** (`/Home/About`) - Application information

Try creating, editing, and deleting employees to see the app in action!

## Learning Paths

Choose your learning path based on your role:

### For Developers

**Goal**: Understand code modernization patterns

1. **Explore Legacy Application**
   - Open `src/legacy/LegacyWebApp/LegacyWebApp.sln`
   - Review `Controllers/EmployeesController.cs` - note the anti-patterns
   - Look at `Models/EmployeeContext.cs` - see EF6 implementation
   - Check `Web.config` - traditional configuration approach

2. **Compare with Modern Application**
   - Open `src/modernized/ModernWebApp/ModernWebApp.csproj`
   - Review `Controllers/EmployeesController.cs` - async/await patterns
   - Look at `Data/EmployeeContext.cs` - EF Core 8 implementation
   - Check `Program.cs` - modern DI and middleware
   - Review `appsettings.json` - configuration best practices

3. **Step-by-Step Modernization**
   - Follow [docs/02-modernization-plan.md](../docs/02-modernization-plan.md)
   - Try each transformation step yourself
   - Use GitHub Copilot to assist with refactoring

4. **Test Locally**
   ```powershell
   # Run the modern application
   cd src/modernized/ModernWebApp
   dotnet run
   
   # Open browser to https://localhost:5001
   ```

### For DevOps Engineers

**Goal**: Deploy infrastructure and configure CI/CD

1. **Review Infrastructure as Code**
   - Open `infrastructure/bicep/main.bicep`
   - Understand module structure
   - Note Azure Government-specific configurations

2. **Configure Azure Government**
   ```powershell
   # Set cloud environment
   az cloud set --name AzureUSGovernment
   az login
   
   # Verify subscription
   az account show
   ```

3. **Deploy Infrastructure**
   ```powershell
   # Run deployment script
   cd infrastructure/scripts
   ./deploy-azure.ps1 `
     -SubscriptionId "<your-subscription-id>" `
     -Location "usgovvirginia" `
     -Environment "dev"
   ```

4. **Configure GitHub Actions**
   - Follow [.github/workflows/README.md](../.github/workflows/README.md)
   - Create service principal
   - Configure repository secrets
   - Set up environment protection rules

5. **Run First Deployment**
   - Push code to trigger workflow
   - Monitor deployment in Actions tab
   - Verify application in Azure portal

### For Architects

**Goal**: Understand migration strategy and decisions

1. **Review Assessment Document**
   - Read [docs/01-assessment.md](../docs/01-assessment.md)
   - Note complexity estimates
   - Review risk analysis

2. **Study Migration Architecture**
   - Compare legacy vs. modern architecture diagrams
   - Understand service dependencies
   - Review security improvements

3. **Evaluate Azure Services**
   - App Service vs. AKS considerations
   - Azure SQL vs. SQL MI trade-offs
   - Key Vault integration patterns
   - Application Insights monitoring

4. **Review Cost Implications**
   - Check SKU selections in Bicep templates
   - Note scaling capabilities
   - Consider reserved instances

## Common Tasks with GitHub Copilot

### Task 1: Add New Entity to Modern Application

**Prompt**: 
> "Add a new Project entity to the modern application with properties: Id (int), Name (string), Description (string), StartDate (DateTime), EndDate (DateTime?), Budget (decimal). Include relationship to Employee (ProjectManager). Update the DbContext, create a controller, and add migration."

**What Copilot Will Help With**:
- Create `Models/Project.cs`
- Update `Data/EmployeeContext.cs`
- Generate `Controllers/ProjectsController.cs`
- Create EF Core migration

### Task 2: Add Authentication to Modern App

**Prompt**:
> "Add Azure AD authentication to the modern application for Azure Government. Configure in Program.cs and update appsettings.json. Add [Authorize] attributes to controllers."

**What Copilot Will Help With**:
- NuGet package references
- Azure AD configuration
- authentication middleware setup
- Controller authorization

### Task 3: Add Health Checks

**Prompt**:
> "Add comprehensive health checks to the modern application including database connectivity, Key Vault access, and memory usage. Create a /health endpoint with detailed status."

**What Copilot Will Help With**:
- Health check middleware configuration
- Custom health check implementations
- JSON response formatting
- Integration with Application Insights

### Task 4: Improve Error Handling

**Prompt**:
> "Improve error handling in the Employees controller. Add global exception handling middleware, structured logging for errors, and user-friendly error pages for production."

**What Copilot Will Help With**:
- Exception middleware creation
- Structured logging patterns
- Custom error pages
- Problem details responses

## Step-by-Step Full Demo

This 30-minute demo walks through the entire migration:

### Phase 1: Understand the Legacy App (5 min)

1. Open legacy application
2. Run it locally (if possible)
3. Review database schema
4. Identify anti-patterns using Copilot:
   - Ask: "Review EmployeesController.cs and identify anti-patterns"
   - Ask: "What security vulnerabilities exist in this code?"

### Phase 2: Explore Modernization (10 min)

1. Compare legacy vs. modern side-by-side
2. Ask Copilot to explain specific changes:
   - "Explain the difference between these two implementations of the Index action"
   - "Why is dependency injection better than direct instantiation?"
3. Try modernizing one method yourself with Copilot assistance

### Phase 3: Deploy Infrastructure (10 min)

1. Review Bicep templates
2. Run deployment script
3. Monitor resource creation in Azure portal
4. Verify resources in Azure Government

### Phase 4: Deploy Application (5 min)

1. Configure GitHub Actions secrets
2. Push code to trigger deployment
3. Watch workflow execution
4. Test deployed application

## Troubleshooting Guide

### Issue: Can't Build Legacy Application

**Symptoms**: Build errors with .NET Framework 4.6.1

**Solutions**:
1. Install .NET Framework 4.6.1 Developer Pack
2. Ensure Visual Studio has .NET Framework tools installed
3. Restore NuGet packages: `nuget restore`

### Issue: Database Connection Fails

**Symptoms**: "Cannot connect to database" errors

**Solutions**:
1. Verify SQL Server is running
2. Check connection string in Web.config/appsettings.json
3. Ensure database exists: Run InitialSchema.sql
4. Check SQL Server authentication mode (Windows/SQL)

### Issue: Azure Deployment Fails

**Symptoms**: Bicep deployment errors

**Solutions**:
1. Verify Azure Government subscription is active
2. Check resource naming conflicts
3. Ensure service principal has Contributor role
4. Review activity log in Azure portal

### Issue: GitHub Actions Authentication Fails

**Symptoms**: "Authentication failed" in workflow

**Solutions**:
1. Verify service principal credentials in secrets
2. Check Azure Government cloud environment setting
3. Ensure service principal hasn't expired
4. Confirm subscription ID is correct

## Next Steps

After completing the getting started guide:

1. **Customize the Application**
   - Add your own features
   - Implement additional entities
   - Enhance UI with modern frameworks

2. **Enhance Security**
   - Add authentication (Azure AD)
   - Implement authorization policies
   - Enable SSL/TLS best practices
   - Add security headers

3. **Improve Monitoring**
   - Configure Application Insights dashboards
   - Set up alerts for failures
   - Implement custom metrics
   - Add distributed tracing

4. **Optimize Performance**
   - Add caching (Redis)
   - Implement query optimization
   - Configure CDN for static content
   - Add database indexing

5. **Add Testing**
   - Unit tests for business logic
   - Integration tests for API
   - Load testing with Azure Load Testing
   - Security testing (OWASP ZAP)

## Learning Resources

### Microsoft Documentation

- [Migrate .NET apps to Azure](https://docs.microsoft.com/en-us/azure/architecture/guide/modernize/migrate-dotnet-apps)
- [Azure Government Documentation](https://docs.microsoft.com/en-us/azure/azure-government/)
- [ASP.NET Core Best Practices](https://docs.microsoft.com/en-us/aspnet/core/fundamentals/best-practices)
- [EF Core Documentation](https://docs.microsoft.com/en-us/ef/core/)

### GitHub Copilot Tips

- [GitHub Copilot Documentation](https://docs.github.com/en/copilot)
- [Effective Prompting Guide](https://github.blog/2023-06-20-how-to-write-better-prompts-for-github-copilot/)
- [Best Practices for Copilot in VS Code](https://code.visualstudio.com/docs/copilot/overview)

### Azure Architecture

- [Azure Architecture Center](https://docs.microsoft.com/en-us/azure/architecture/)
- [Cloud Adoption Framework](https://docs.microsoft.com/en-us/azure/cloud-adoption-framework/)
- [Well-Architected Framework](https://docs.microsoft.com/en-us/azure/architecture/framework/)

## Getting Help

- **GitHub Issues**: Report bugs or request features
- **Discussions**: Ask questions and share experiences
- **Azure Support**: For Azure-specific questions
- **Community**: Azure Government community forums

## Contributing

Want to improve this demo project?

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

Ideas for contributions:
- Additional modernization patterns
- More complex scenarios (microservices, containers)
- Additional Azure services integration
- Improved documentation
- Video tutorials
- Terraform/Pulumi alternatives

---

**Happy Migrating! 🚀**

For questions or feedback, please open an issue in the repository.
