# Workshop Quick Reference

## Environment Setup

### Required Tools
- ✅ Visual Studio 2022 (for legacy app)
- ✅ .NET 8 SDK
- ✅ .NET Framework 4.6.1 Developer Pack
- ✅ Docker Desktop
- ✅ Azure CLI (configured for Azure Government)
- ✅ GitHub Copilot enabled

### Start Database
```powershell
docker start sql-server-demo

# Or if first time:
docker run -e "ACCEPT_EULA=Y" -e "MSSQL_SA_PASSWORD=YourStrong!Passw0rd" `
  -p 1433:1433 --name sql-server-demo `
  -d mcr.microsoft.com/mssql/server:2022-latest
  
Get-Content src/legacy/Database/InitialSchema.sql | `
  docker exec -i sql-server-demo /opt/mssql-tools18/bin/sqlcmd `
  -S localhost -U sa -P "YourStrong!Passw0rd" -C
```

---

## Workshop Phases (3.5 hours)

### Phase 1: Legacy App Assessment (15 min)
**Tool**: Visual Studio
**Activity**: Run and explore legacy app
```powershell
# Open in Visual Studio
start src\legacy\LegacyWebApp\LegacyWebApp.csproj
# Press F5 to run
```

**Anti-patterns to identify:**
- ❌ Direct DbContext instantiation
- ❌ Synchronous operations
- ❌ ViewBag overuse
- ❌ No dependency injection
- ❌ Web.config secrets

---

### Phase 2: Modernize to .NET 8 (60 min)
**Tool**: VS Code or Visual Studio + Copilot

**Key Commands:**
```powershell
# Create new project
dotnet new mvc -n ModernWebApp -f net8.0
cd ModernWebApp

# Add packages (Copilot will suggest)
dotnet add package Microsoft.EntityFrameworkCore.SqlServer
dotnet add package Microsoft.EntityFrameworkCore.Tools

# Run modernized app
dotnet run --urls http://localhost:5000
```

**Copilot Prompts:**
- "Create EF Core DbContext for Employee and Department entities"
- "Convert this controller to use async/await patterns"
- "Add structured logging with ILogger"
- "Create dependency injection setup in Program.cs"

---

### Phase 3: Containerization (30 min)
**Tool**: Docker + Copilot

**Activity**: Containerize modernized app

```powershell
# Create Dockerfile (use Copilot)
# Prompt: "Create multi-stage Dockerfile for .NET 8 app"

# Build image
docker build -t employee-app:latest .

# Run container
docker run -d -p 8080:8080 `
  -e "ConnectionStrings__EmployeeConnection=Server=host.docker.internal,1433;Database=EmployeeDB;User Id=sa;Password=YourStrong!Passw0rd;TrustServerCertificate=true" `
  employee-app:latest

# Or use Docker Compose
docker-compose up -d
```

**Reference**: [docs/05-containerization-lab.md](docs/05-containerization-lab.md)

---

### Phase 4: Azure Integration (20 min)
**Tool**: VS Code + Copilot

**Add Azure components:**
```csharp
// Copilot prompt: "Add Azure Key Vault configuration"
// Copilot prompt: "Add Application Insights telemetry"
// Copilot prompt: "Add health check endpoints"
```

---

### Phase 5: Deploy to Azure (40 min)
**Tool**: Azure CLI + Bicep

```powershell
# Login to Azure Government
az cloud set --name AzureUSGovernment
az login

# Create resource group
az group create --name rg-employee-app --location usgovvirginia

# Deploy infrastructure
az deployment group create `
  --resource-group rg-employee-app `
  --template-file infrastructure/bicep/main.bicep

# Push container to ACR
az acr build --registry <your-acr> --image employee-app:v1 .

# Deploy to App Service
az webapp create --resource-group rg-employee-app `
  --plan <app-plan> --name <app-name> `
  --deployment-container-image-name <acr>.azurecr.us/employee-app:v1
```

---

### Phase 6: CI/CD (25 min)
**Tool**: GitHub Actions

Create `.github/workflows/deploy.yml` with Copilot:
- Prompt: "Create GitHub Actions workflow for .NET 8 Docker app deployment to Azure"

---

## Troubleshooting

### Database Connection Issues
```powershell
# Test SQL Server
docker exec sql-server-demo /opt/mssql-tools18/bin/sqlcmd `
  -S localhost -U sa -P "YourStrong!Passw0rd" -C -Q "SELECT @@VERSION"
```

### Container Issues
```powershell
# View logs
docker logs <container-id>

# Inspect container
docker inspect <container-id>

# Test connectivity
docker exec <container> ping sqlserver
```

### Visual Studio Issues
- Clean solution: Build → Clean Solution
- Rebuild: Build → Rebuild Solution
- Reset IIS Express: Delete `.vs` folder

---

## Success Checklist

- [ ] Legacy app runs in Visual Studio
- [ ] Modernized .NET 8 app runs locally
- [ ] Container builds successfully
- [ ] Container runs with Docker Compose
- [ ] App deployed to Azure
- [ ] CI/CD pipeline working
- [ ] All databases migrated
- [ ] Monitoring configured

---

## Key Differences: Legacy vs Modern

| Aspect | Legacy (.NET Framework) | Modern (.NET 8) |
|--------|------------------------|-----------------|
| **Hosting** | IIS, Windows-only | Cross-platform, containers |
| **DI** | Manual, none | Built-in DI container |
| **Async** | Rarely used | Async/await everywhere |
| **Config** | Web.config XML | appsettings.json |
| **Logging** | Debug.WriteLine | ILogger<T> |
| **Deployment** | MSI, Web Deploy | Containers, ZIP deploy |
| **Cloud** | Difficult | Native support |

---

## Lab Documentation

- [01-assessment.md](docs/01-assessment.md) - Legacy app assessment
- [02-modernization-plan.md](docs/02-modernization-plan.md) - Modernization patterns
- [05-containerization-lab.md](docs/05-containerization-lab.md) - Container lab
- [03-azure-migration-plan.md](docs/03-azure-migration-plan.md) - Azure deployment
- [04-deployment-guide.md](docs/04-deployment-guide.md) - CI/CD setup

---

## Common Copilot Prompts

**For Modernization:**
- "Convert this synchronous method to async/await"
- "Replace ViewBag with strongly-typed view model"
- "Add dependency injection for this service"
- "Create EF Core migration for this model"

**For Containerization:**
- "Create optimized multi-stage Dockerfile for .NET 8"
- "Create docker-compose with app and database"
- "Add .dockerignore for .NET project"

**For Azure:**
- "Create Bicep template for App Service with SQL"
- "Add Azure Key Vault configuration"
- "Create GitHub Actions for container deployment"

---

**Quick Links:**
- Database: localhost:1433 (sa/YourStrong!Passw0rd)
- Legacy App: http://localhost:[IISExpress-random-port]
- Modern App: http://localhost:5000
- Container App: http://localhost:8080
