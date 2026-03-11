# Session Notes - March 11, 2026

## Session Overview
**Goal**: Prepare a live .NET modernization workshop for Azure Government migration  
**Duration**: Full session restructuring project from demo to interactive workshop  
**Outcome**: Complete workshop materials ready for 3.5-hour live session

---

## What We Accomplished Today

### 1. Database Setup ✅
**Created SQL Server 2022 container:**
```powershell
docker run -e "ACCEPT_EULA=Y" -e "MSSQL_SA_PASSWORD=YourStrong!Passw0rd" `
  -p 1433:1433 --name sql-server-demo `
  -d mcr.microsoft.com/mssql/server:2022-latest
```

**Initialized EmployeeDB:**
- 10 employees across 5 departments
- Stored procedures for department statistics
- Views for employee summaries
- Connection: `localhost:1433` (sa/YourStrong!Passw0rd)
- Container name: `sql-server-demo`

**Verification:**
```powershell
docker exec sql-server-demo /opt/mssql-tools18/bin/sqlcmd `
  -S localhost -U sa -P "YourStrong!Passw0rd" -C `
  -Q "SELECT COUNT(*) as EmployeeCount FROM EmployeeDB.dbo.Employees"
```

---

### 2. Project Restructuring - Critical Pivot ✅

**Initial State**: Project had both legacy and modernized apps (reference demo approach)

**Problem Identified**: 
- User got 404 errors accessing sites
- Questioned why "modernized" app already existed
- Realized workshop intent was unclear

**User Decision**: 
> "I want option B. fully function legacy app w/ DB. then we use copilot during the workshop to modernize step by step."

**Actions Taken**:
- ❌ **DELETED** entire `src/modernized/` folder
- ✅ **CREATED** complete legacy app with Views
- ✅ **UPDATED** all documentation to reflect live workshop approach

**Rationale**: Workshop participants should build the modernized version themselves using GitHub Copilot during the session, not have it pre-built.

---

### 3. Legacy Application Completion ✅

**Created 10 Razor Views for fully functional CRUD app:**

**Layout & Shared:**
- `Views/Shared/_Layout.cshtml` - Bootstrap 3 layout with legacy badge
- `Views/_ViewStart.cshtml` - Layout configuration
- `Views/Web.config` - View engine configuration

**Home Section:**
- `Views/Home/Index.cshtml` - Dashboard with workshop context
- `Views/Home/About.cshtml` - Application information page

**Employee CRUD:**
- `Views/Employees/Index.cshtml` - Employee list with search/filter
- `Views/Employees/Details.cshtml` - Employee detail view
- `Views/Employees/Create.cshtml` - Create employee form
- `Views/Employees/Edit.cshtml` - Edit employee form
- `Views/Employees/Delete.cshtml` - Delete confirmation

**Application Startup Files:**
- `Global.asax.cs` - Application lifecycle hooks
- `App_Start/RouteConfig.cs` - MVC routing configuration
- `App_Start/BundleConfig.cs` - Script/CSS bundling

**Key Features Preserved:**
- ❌ Direct DbContext instantiation (anti-pattern for learning)
- ❌ Synchronous database operations
- ❌ ViewBag usage instead of view models
- ❌ No dependency injection
- ❌ Secrets in Web.config
- ✅ All intentional anti-patterns for workshop discussion

---

### 4. Containerization Lab Addition ✅

**User Enhancement Request**:
> "I also want to do a lab where we containerize the app as part of the modernization strategy"

**Created Complete Lab Materials:**

**1. Dockerfile Template** (`infrastructure/docker/Dockerfile.template`):
```dockerfile
# Multi-stage build for .NET 8 app
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
# Build stage with optimization
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS runtime
# Minimal runtime image
```

**2. Docker Compose** (`infrastructure/docker/docker-compose.yml`):
```yaml
services:
  webapp:
    build: ../../src/modernized/ModernWebApp
    ports: ["8080:8080"]
  sqlserver:
    image: mcr.microsoft.com/mssql/server:2022-latest
    environment:
      - ACCEPT_EULA=Y
      - MSSQL_SA_PASSWORD=YourStrong!Passw0rd
```

**3. Lab Guide** (`docs/05-containerization-lab.md`):
- 30-minute hands-on lab
- Step-by-step Dockerfile creation with Copilot
- Container building and testing
- Docker Compose orchestration
- Optimization techniques
- Azure Container Registry preparation
- Troubleshooting section

**Workshop Timeline Extended**: 2.5 hours → **3.5 hours** (added 1 hour for containerization)

---

### 5. Documentation Updates ✅

**Updated Files:**

**README.md**:
- Workshop overview updated to 3.5 hours
- Added Phase 3: Containerization (30 min)
- Reorganized deployment phases
- Added container deployment options

**PROJECT-SUMMARY.md**:
- Updated timeline table to 3.5 hours
- Added containerization phase details
- Updated total workshop duration

**GETTING-STARTED.md**:
- Emphasized Visual Studio requirement for legacy app
- Added Docker Desktop to prerequisites
- Updated workshop flow description

**NEW: WORKSHOP-GUIDE.md**:
- Quick reference for facilitators
- All required commands (database, Docker, Azure CLI)
- Common Copilot prompts by phase
- Troubleshooting guide
- Success checklist
- Side-by-side comparison: Legacy vs Modern

---

### 6. Tooling Decisions ✅

**Visual Studio vs VS Code Discussion**:

**Question**: User asked why directing to Visual Studio instead of VS Code

**Reason**: .NET Framework 4.6.1 requires:
- IIS Express (built into Visual Studio)
- Windows-specific tooling
- Complex manual configuration in VS Code

**Final Decision**:
> "Let's keep the scenario to use Visual Studio because I also want to do a lab where we containerize the app"

**Workshop Tool Stack**:
- ✅ **Visual Studio 2022** - For legacy app (Phase 1)
- ✅ **VS Code or Visual Studio** - For modern app (Phase 2) - participant choice
- ✅ **Docker Desktop** - For containerization (Phase 3)
- ✅ **Azure CLI** - For deployment (Phases 4-5)
- ✅ **GitHub Copilot** - Throughout all phases

---

## Workshop Flow (3.5 Hours)

### **Phase 1: Assess Legacy Application (15 min)**
**Tool**: Visual Studio 2022  
**Activity**: Run and explore existing legacy app

**Steps**:
1. Open `src/legacy/LegacyWebApp/LegacyWebApp.csproj` in Visual Studio
2. Press F5 to run with IIS Express
3. Test CRUD operations (Create, Read, Update, Delete employees)
4. Review code for anti-patterns

**Anti-patterns to identify**:
- Direct DbContext instantiation in controllers
- Synchronous database operations
- ViewBag instead of strongly-typed models
- No dependency injection
- Connection strings in Web.config
- No structured logging

**Deliverable**: Anti-pattern assessment document

---

### **Phase 2: Modernize to .NET 8 (60 min)**
**Tool**: VS Code or Visual Studio + GitHub Copilot  
**Activity**: Build modern version with Copilot assistance

**Steps**:
1. Create new .NET 8 ASP.NET Core MVC project
2. Migrate models (Employee, Department)
3. Create EF Core DbContext
4. Convert to async/await patterns
5. Implement dependency injection
6. Add structured logging (ILogger)
7. Create appsettings.json configuration
8. Build Razor views
9. Test locally

**Key Copilot Prompts**:
- "Create EF Core DbContext for Employee and Department entities"
- "Convert this controller to use async/await patterns"
- "Add dependency injection setup in Program.cs"
- "Create strongly-typed view model instead of ViewBag"

**Deliverable**: Working .NET 8 application running on localhost:5000

---

### **Phase 3: Containerize Application (30 min)** ⭐ NEW
**Tool**: Docker Desktop + GitHub Copilot  
**Activity**: Containerize the modernized .NET 8 app

**Steps**:
1. Create Dockerfile with Copilot (multi-stage build)
2. Create .dockerignore
3. Build Docker image
4. Run container locally
5. Create docker-compose.yml for app + database
6. Test full containerized stack
7. Optimize image size

**Copilot Prompts**:
- "Create optimized multi-stage Dockerfile for .NET 8 web app"
- "Create docker-compose with webapp and SQL Server"
- "Add .dockerignore for .NET project"

**Lab Guide**: See `docs/05-containerization-lab.md`

**Deliverable**: Working containerized app accessible at localhost:8080

---

### **Phase 4: Prepare for Azure (20 min)**
**Tool**: VS Code + GitHub Copilot  
**Activity**: Add Azure-specific integrations

**Steps**:
1. Add Azure Key Vault configuration
2. Configure Application Insights
3. Add health check endpoints
4. Update Bicep templates
5. Configure environment-specific settings

**Copilot Prompts**:
- "Add Azure Key Vault configuration for .NET 8"
- "Add Application Insights telemetry"
- "Create health check endpoints for SQL and app"

**Deliverable**: Azure-ready application code

---

### **Phase 5: Deploy to Azure Government (40 min)**
**Tool**: Azure CLI + Bicep  
**Activity**: Deploy to Azure Government Cloud

**Steps**:
1. Login to Azure Government
2. Create resource group (usgovvirginia)
3. Deploy Bicep infrastructure
4. Push container to Azure Container Registry
5. Migrate database to Azure SQL
6. Deploy to App Service or Container Apps
7. Configure connection strings in Key Vault
8. Verify deployment

**Key Commands**:
```powershell
az cloud set --name AzureUSGovernment
az login
az deployment group create --template-file infrastructure/bicep/main.bicep
az acr build --registry <acr-name> --image employee-app:v1 .
```

**Deliverable**: Live application running in Azure Government

---

### **Phase 6: DevSecOps & CI/CD (25 min)**
**Tool**: GitHub Actions + Copilot  
**Activity**: Create automated deployment pipeline

**Steps**:
1. Create GitHub Actions workflow
2. Configure secrets and service principals
3. Add security scanning
4. Set up environment protection rules
5. Test automated deployment

**Copilot Prompts**:
- "Create GitHub Actions workflow for .NET 8 Docker deployment to Azure"
- "Add security scanning steps to workflow"

**Deliverable**: Automated CI/CD pipeline

---

## Current Project State

### ✅ Completed
- [x] SQL Server container running with EmployeeDB
- [x] Legacy app Views created (10 files)
- [x] Legacy app startup files (Global.asax, routes, bundles)
- [x] Modernized folder removed (workshop approach)
- [x] Containerization lab materials created
- [x] Dockerfile template with multi-stage build
- [x] Docker Compose configuration
- [x] Complete containerization lab guide
- [x] All documentation updated to 3.5-hour timeline
- [x] Workshop quick reference guide created
- [x] Memory files updated with preferences

### ⚠️ Pending Validation
- [ ] Legacy app tested in Visual Studio (F5)
- [ ] All CRUD operations verified working
- [ ] Containerization lab materials tested
- [ ] Dockerfile builds successfully
- [ ] Docker Compose stack runs

### 📋 Not Started
- [ ] Workshop dry run / rehearsal
- [ ] Facilitator guide creation (optional)
- [ ] Workshop presentation slides (optional)
- [ ] Azure environment pre-provisioning (optional)

---

## Next Steps

### Immediate (When Visual Studio is Ready)

**1. Test Legacy Application**:
```powershell
# Open in Visual Studio
start src\legacy\LegacyWebApp\LegacyWebApp.csproj

# Press F5 in Visual Studio
# Should launch IIS Express and open browser
```

**Verify**:
- [ ] App launches successfully
- [ ] Home page displays with workshop information
- [ ] Employee list shows all 10 employees
- [ ] Can create new employee
- [ ] Can edit existing employee
- [ ] Can delete employee
- [ ] Can view employee details

**2. Test Database Connection**:
```powershell
# Verify container running
docker ps | Select-String "sql-server-demo"

# Test connection
docker exec sql-server-demo /opt/mssql-tools18/bin/sqlcmd `
  -S localhost -U sa -P "YourStrong!Passw0rd" -C `
  -Q "SELECT e.FirstName, e.LastName, d.DepartmentName FROM EmployeeDB.dbo.Employees e JOIN EmployeeDB.dbo.Departments d ON e.DepartmentId = d.DepartmentId"
```

---

### Before Workshop Day

**1. Validate Containerization Lab**:
- Test Dockerfile template with sample .NET 8 app
- Verify docker-compose.yml works
- Walk through lab guide step-by-step
- Time the lab to confirm 30-minute estimate

**2. Prepare Azure Environment** (Optional):
```powershell
# Pre-create resource group
az cloud set --name AzureUSGovernment
az login
az group create --name rg-workshop-demo --location usgovvirginia

# Optionally pre-deploy infrastructure
az deployment group create `
  --resource-group rg-workshop-demo `
  --template-file infrastructure/bicep/main.bicep
```

**3. Test End-to-End Flow**:
- Complete Phase 1 (legacy app assessment)
- Build sample modernized app in Phase 2
- Containerize in Phase 3
- Deploy to test Azure environment in Phase 4-5

**4. Prepare Materials** (Optional):
- Create PowerPoint slides
- Print quick reference guides
- Set up demo accounts
- Test screen sharing setup

---

### Workshop Day Checklist

**Morning Setup** (30 min before):
- [ ] Start SQL Server container: `docker start sql-server-demo`
- [ ] Verify database accessible
- [ ] Test legacy app in Visual Studio
- [ ] Test Docker Desktop running
- [ ] Test Azure CLI connection to Gov Cloud
- [ ] Test GitHub Copilot enabled
- [ ] Share WORKSHOP-GUIDE.md link with participants

**During Workshop**:
- [ ] Phase 1: Run legacy app demo (15 min)
- [ ] Phase 2: Live code modernization with Copilot (60 min)
- [ ] Phase 3: Containerization lab (30 min)
- [ ] Phase 4: Azure integration (20 min)
- [ ] Phase 5: Azure deployment (40 min)
- [ ] Phase 6: CI/CD setup (25 min)

**Post-Workshop**:
- [ ] Share completed code repository
- [ ] Share Azure resource cleanup scripts
- [ ] Collect feedback
- [ ] Document lessons learned

---

## Key Files Reference

### Documentation
- `README.md` - Workshop overview and phases
- `GETTING-STARTED.md` - Prerequisites and setup
- `PROJECT-SUMMARY.md` - Timeline and structure
- `WORKSHOP-GUIDE.md` - Quick reference for facilitators
- `FILE-MANIFEST.md` - Complete file listing

### Workshop Guides
- `docs/01-assessment.md` - Legacy app assessment guide
- `docs/02-modernization-plan.md` - Modernization strategies
- `docs/05-containerization-lab.md` - Containerization hands-on lab ⭐
- `docs/03-azure-migration-plan.md` - Azure deployment guide
- `docs/04-deployment-guide.md` - CI/CD setup guide

### Infrastructure
- `infrastructure/bicep/main.bicep` - Main infrastructure template
- `infrastructure/docker/Dockerfile.template` - Container build template
- `infrastructure/docker/docker-compose.yml` - Multi-container orchestration

### Application Code
- `src/legacy/LegacyWebApp/` - Complete legacy .NET Framework app
- `src/legacy/Database/InitialSchema.sql` - Database schema and seed data
- `src/modernized/` - Empty (participants build during workshop)

---

## Important Commands

### Database
```powershell
# Start container
docker start sql-server-demo

# Stop container
docker stop sql-server-demo

# View logs
docker logs sql-server-demo

# Query database
docker exec sql-server-demo /opt/mssql-tools18/bin/sqlcmd `
  -S localhost -U sa -P "YourStrong!Passw0rd" -C `
  -Q "SELECT * FROM EmployeeDB.dbo.Employees"
```

### Legacy App
```powershell
# Open in Visual Studio
start src\legacy\LegacyWebApp\LegacyWebApp.csproj
# Then press F5
```

### Modern App (After Phase 2)
```powershell
cd src/modernized/ModernWebApp
dotnet restore
dotnet build
dotnet run --urls http://localhost:5000
```

### Containerization (Phase 3)
```powershell
# Build image
docker build -t employee-app:latest .

# Run container
docker run -d -p 8080:8080 employee-app:latest

# Use compose
docker-compose up -d
docker-compose down
```

### Azure Deployment
```powershell
# Login to Gov Cloud
az cloud set --name AzureUSGovernment
az login

# Deploy infrastructure
az deployment group create \
  --resource-group rg-employee-app \
  --template-file infrastructure/bicep/main.bicep

# Build and push container
az acr build --registry <acr-name> --image employee-app:v1 .
```

---

## Technical Notes

### Database Schema
```sql
-- EmployeeDB structure
Tables:
  - Departments (DepartmentId, DepartmentName)
  - Employees (EmployeeId, FirstName, LastName, Email, DepartmentId, HireDate, Salary)

Stored Procedures:
  - GetDepartmentStatistics
  - GetEmployeesByDepartment

Views:
  - EmployeeSummaryView
```

### Connection Strings
```xml
<!-- Legacy App (Web.config) -->
<connectionStrings>
  <add name="EmployeeConnection" 
       connectionString="Server=localhost,1433;Database=EmployeeDB;User Id=sa;Password=YourStrong!Passw0rd;TrustServerCertificate=true" 
       providerName="System.Data.SqlClient" />
</connectionStrings>
```

```json
// Modern App (appsettings.json)
{
  "ConnectionStrings": {
    "EmployeeConnection": "Server=localhost,1433;Database=EmployeeDB;User Id=sa;Password=YourStrong!Passw0rd;TrustServerCertificate=true"
  }
}
```

---

## Troubleshooting

### Issue: Visual Studio won't run legacy app
**Solution**: 
- Rebuild solution: Build → Rebuild Solution
- Clean solution: Build → Clean Solution
- Delete `.vs` folder in solution directory
- Ensure IIS Express is installed with Visual Studio

### Issue: Database connection fails
**Solution**:
```powershell
# Verify container running
docker ps

# Restart if needed
docker restart sql-server-demo

# Check logs
docker logs sql-server-demo

# Test connection
docker exec sql-server-demo /opt/mssql-tools18/bin/sqlcmd `
  -S localhost -U sa -P "YourStrong!Passw0rd" -C -Q "SELECT @@VERSION"
```

### Issue: Container build fails
**Solution**:
- Check Dockerfile syntax
- Verify .dockerignore exists
- Ensure in correct directory
- Check Docker Desktop running

### Issue: Azure deployment fails
**Solution**:
- Verify logged into Azure Government: `az cloud show`
- Check service principal permissions
- Verify resource names are globally unique
- Check quota limits in Gov Cloud region

---

## Workshop Success Metrics

**Participant Outcomes**:
- [ ] Can identify legacy app anti-patterns
- [ ] Understand .NET 8 modernization benefits
- [ ] Successful modernization using Copilot
- [ ] Working containerized application
- [ ] Successful Azure Government deployment
- [ ] Functional CI/CD pipeline

**Technical Outcomes**:
- [ ] 100% of participants complete Phase 1-2
- [ ] 90%+ complete containerization lab
- [ ] 80%+ successfully deploy to Azure
- [ ] All deployments pass health checks

**Feedback Goals**:
- [ ] 4.5+ average rating (1-5 scale)
- [ ] 90%+ would recommend to colleague
- [ ] Copilot value clearly demonstrated

---

## Contact & Resources

**Project Repository**: https://github.com/wtomaz808/appmigrationdemo  
**Azure Government Portal**: https://portal.azure.us  
**Copilot Documentation**: https://docs.github.com/copilot  
**Container Registry**: (Add ACR URL after creation)

---

## Session End Notes

**Status**: Workshop materials complete, pending Visual Studio validation  
**Next Session**: Test legacy app in Visual Studio, validate containerization lab  
**Blocker**: Visual Studio acquisition in progress  
**Ready to Deliver**: Yes, pending final testing

**Last Updated**: March 11, 2026  
**Created By**: GitHub Copilot Agent  
**Session Duration**: Full restructuring session

---

## Quick Start (Next Session)

```powershell
# 1. Start database
docker start sql-server-demo

# 2. Open legacy app in Visual Studio
start src\legacy\LegacyWebApp\LegacyWebApp.csproj

# 3. Press F5 to run
# 4. Test all CRUD operations
# 5. Review session-notes.md and WORKSHOP-GUIDE.md
```

**Ready to continue!** 🚀
