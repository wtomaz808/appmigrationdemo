# Legacy .NET Application Modernization & Azure Government Migration Workshop

## 🎯 Workshop Overview

This is a **hands-on workshop** where you'll modernize a legacy on-premises .NET application and migrate it to **Azure Government Cloud**, using **GitHub Copilot** to accelerate every stage of the modernization journey.

**Repository**: https://github.com/wtomaz808/appmigrationdemo

## 📋 Workshop Scenario

**What You Start With:**
- ✅ **Fully functional** legacy ASP.NET MVC 5 application (.NET Framework 4.6.1)
- ✅ Running SQL Server database (Docker container) with sample data
- ✅ Complete CRUD functionality for employee management
- ✅ Intentional legacy patterns and anti-patterns to modernize

**What You'll Build During the Workshop:**
- 🚀 Modern ASP.NET Core application (.NET 8)
- ☁️ Azure App Service deployment (Azure Government)
- 🗄️ Azure SQL Database migration
- 📊 Application Insights monitoring
- 🔐 Azure Key Vault integration
- 🔄 CI/CD with GitHub Actions

## 🗺️ Workshop Journey (You'll Complete During Workshop)

### Phase 1: Assess the Legacy Application (15 min)
**Using Visual Studio:**
- Run the legacy app (F5 in Visual Studio)
- Explore CRUD functionality
- Identify anti-patterns and technical debt
- Review database schema and data
- Document modernization opportunities

### Phase 2: Modernize to .NET 8 (60 min)
**Using GitHub Copilot in VS Code or Visual Studio:**
- Create a new .NET 8 ASP.NET Core project
- Migrate models and data context to EF Core 8
- Convert controllers to async/await patterns
- Implement dependency injection
- Add structured logging
- Create modern configuration (appsettings.json)
- Build Razor views with modern patterns
- Test the modernized app locally

### Phase 3: Containerize the Application (30 min)
**Hands-on with Docker:**
- Create optimized Dockerfile with GitHub Copilot
- Build multi-stage container image
- Run containerized app locally
- Create Docker Compose for app + database
- Test the full containerized stack
- Learn container best practices

### Phase 4: Prepare for Azure (20 min)
**Using GitHub Copilot, you'll:**
- Add Azure Key Vault integration
- Configure Application Insights
- Add health check endpoints
- Update Bicep templates for container deployment
- Configure environment-specific settings

### Phase 5: Deploy to Azure Government (40 min)
- Provision Azure resources (Container Registry, App Service/Container Apps)
- Push container image to Azure Container Registry
- Migrate database to Azure SQL
- Deploy containerized app to Azure
- Configure monitoring and alerts
- Verify deployment and test live app

### Phase 6: DevSecOps (25 min)Quick start guide
├── docs/                              # Reference documentation
│   ├── 01-assessment.md              # Assessment template & guidance
│   ├── 02-modernization-plan.md      # Modernization patterns reference
│   ├── 03-azure-migration-plan.md    # Azure Gov migration guide
│   └── 04-deployment-guide.md        # Deployment procedures
├── infrastructure/                    # Azure infrastructure (Bicep)
│   ├── bicep/                        # Infrastructure as Code templates
│   └── scripts/                      # Deployment automation scripts
├── src/
│   └── legacy/                       # ✅ STARTING POINT
│       ├── LegacyWebApp/             # Fully functional legacy app
│       └── Database/                  # SQL schema and seed data
└── (You'll create src/modern during the workshop)oject Structure

```
appmigration_demo/
├── README.md                          # This file
├── GETTING-STARTED.md                 # Step-by-step setup guide
├── docs/                              # Documentation
│   ├── 01-assessment.md              # Initial assessment & inventory
│   ├── 02-modernization-plan.md      # Modernization strategy
│   ├── 03-azure-migration-plan.md    # Azure Gov migration plan
│   └── 04-deployment-guide.md        # Step-by-step deployment
├── src/
│   ├── legacy/                        # Original .NET Framework 4.6.1 app
│   │   ├── LegacyWebApp/             # ASP.NET MVC application
│   │   └── Database/                  # SQL Server scripts
│   └── modernized/                    # Modern .NET 8 app
│       └── ModernWebApp/             # ASP.NET Core application
├── infrastructure/                    # Infrastructure as Code
│   ├── bicep/                        # Azure Bicep templates
│   │   ├── main.bicep                # Main orchestration template
│   │   └── modules/                  # Modular resource definitions
│   │       ├── app-service.bicep     # App Service & Plan
│   │       ├── sql-server.bicep      # Azure SQL Database
│   │       ├── key-vault.bicep       # Key Vault for secrets
│   │       ├── app-insights.bicep    # Application Insights
│   │       └── log-analytics.bicep   # Log Analytics workspace
│   └── scripts/                      # Deployment automation
│       └── deploy-azure.ps1          # PowerShell deployment script
└── .github/
    └── workflows/                     # CI/CD pipelines
        ├── azure-deploy.yml          # Build & deploy workflow
        ├── database-migration.yml    # DB migration workflow
        └── README.md                 # Workflow documentation
```

## 🚀 Quick Start

**New to this project?** Start here → **[GETTING-STARTED.md](GETTING-STARTED.md)**

The Getting Started guide provides:
- Step-by-step setup instructions
- Learning paths for different roles (Developer, DevOps, Architect)
- Common tasks with GitHub Copilot
- 30-minute full demo walkthrough
- Troubleshooting guide

### Prerequisites

- Visual Studio 2022 or VS Code
- .NET Framework 4.6.1 SDK (for legacy app)
- .NET 8 SDK (for modern app)
- SQL Server 2014+ or SQL Server Express (for local development)
- Azure Government subscription
- Azure CLI configured for Azure Government
- Git and GitHub account

### Running the Legacy Application Locally

1. **Restore the database:**
   ```powershell
   cd src/legacy/Database
   sqlcmd -S localhost -i InitialSchema.sql
   ```

2. **Open and run the application:**
   ```powershell
   cd src/legacy/LegacyWebApp
   dotnet restore
   # Open in Visual Studio and press F5
   ```

### Running the Modernized Application Locally

1. **Update connection string in appsettings.json**

2. **Run the application:**
   ```powershell
   cd src/modernized/ModernWebApp
   dotnet restore
   dotnet run
   ```

## � CI/CD with GitHub Actions

This project includes production-ready GitHub Actions workflows for automated deployment to Azure Government:

### Workflows

1. **[azure-deploy.yml](.github/workflows/azure-deploy.yml)** - Build, test, and deploy application
   - Automatic deployment: `main` → Production, `develop` → Staging
   - Security scanning with CodeQL
   - Smoke tests and health checks
   - Environment-based approvals

2. **[database-migration.yml](.github/workflows/database-migration.yml)** - Database schema migrations
   - Manual trigger with environment selection
   - EF Core migrations with automatic backup
   - Schema verification and rollback support

### Setup

1. Configure Azure service principal for GitHub Actions
2. Set repository secrets (credentials, connection strings)
3. Configure environment protection rules
4. Push code to trigger deployment

**Full setup guide:** [.github/workflows/README.md](.github/workflows/README.md)

## �🔧 Modernization with GitHub Copilot

This project demonstrates how GitHub Copilot assists with:

1. **Code Assessment**: Ask Copilot to analyze legacy code and identify issues
2. **Migration Planning**: Generate modernization roadmaps
3. **Code Conversion**: Convert .NET Framework code to .NET Core/8
4. **IaC Generation**: Create Bicep templates for Azure resources
5. **Security Hardening**: Implement security best practices
6. **Testing**: Generate unit and integration tests
7. **Documentation**: Auto-generate deployment guides

### Example Copilot Prompts

- "Analyze this legacy .NET Framework code and identify modernization opportunities"
- "Convert this ASP.NET MVC controller to ASP.NET Core MVC"
- "Create a Bicep template for Azure App Service in Azure Government"
- "Generate a GitHub Actions workflow for CI/CD to Azure Gov"

## 🏛️ Azure Government Specific Considerations

- Using Azure Government endpoints (.usgovcloudapi.net)
- Compliance with FedRAMP, DoD IL2-5 requirements
- Networking isolation and private endpoints
- Government-specific SKUs and regions

## 📚 Documentation

Detailed guides are available in the `docs/` folder:

1. **[Assessment Guide](docs/01-assessment.md)** - How to assess your legacy application
2. **[Modernization Plan](docs/02-modernization-plan.md)** - Step-by-step modernization process
3. **[Azure Migration Plan](docs/03-azure-migration-plan.md)** - Migrating to Azure Government
4. **[Deployment Guide](docs/04-deployment-guide.md)** - CI/CD and deployment procedures

## 🤝 Contributing

This is a demonstration project. Feel free to use it as a template for your own modernization efforts.

## 📄 License

MIT License - feel free to use this for your own projects.

## 🔗 Additional Resources

- [Azure Government Documentation](https://docs.microsoft.com/en-us/azure/azure-government/)
- [.NET Upgrade Assistant](https://dotnet.microsoft.com/platform/upgrade-assistant)
- [Azure App Service Migration Tools](https://azure.microsoft.com/services/app-service/migration-tools/)
- [GitHub Copilot Documentation](https://docs.github.com/copilot)
