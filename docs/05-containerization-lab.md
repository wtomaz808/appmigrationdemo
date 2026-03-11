# Lab 3: Containerize the Modernized Application

## Overview

In this lab, you'll containerize your modernized .NET 8 application using Docker, demonstrating a key step in cloud-native modernization.

**Duration**: 30 minutes

**Prerequisites**:
- Completed Lab 2 (Modernization to .NET 8)
- Docker Desktop installed and running
- Modernized app running locally

---

## Learning Objectives

By the end of this lab, you will:
- ✅ Understand multi-stage Docker builds
- ✅ Create optimized container images for .NET applications
- ✅ Use Docker Compose for local multi-container environments
- ✅ Configure containerized apps for different environments
- ✅ Prepare containers for Azure deployment

---

## Part 1: Create a Dockerfile (15 minutes)

### Step 1: Create Dockerfile

In your modernized app folder (`src/modern/ModernWebApp/`), create a new file named `Dockerfile`:

```powershell
# Navigate to your modernized app
cd src/modern/ModernWebApp

# Create Dockerfile
New-Item -Name "Dockerfile" -ItemType File
```

### Step 2: Use GitHub Copilot to Generate Dockerfile

**Prompt for Copilot:**
```
Create a multi-stage Dockerfile for this ASP.NET Core 8 application that:
1. Uses SDK image for building
2. Uses smaller runtime image for final container
3. Exposes port 8080
4. Sets production environment variables
5. Optimizes for layer caching
```

**Expected Dockerfile structure:**
- **Stage 1 (build)**: Use `mcr.microsoft.com/dotnet/sdk:8.0` to build the app
- **Stage 2 (publish)**: Publish the app in Release mode
- **Stage 3 (runtime)**: Use `mcr.microsoft.com/dotnet/aspnet:8.0` (smaller!)
- **Final image**: Only contains runtime + published app

### Step 3: Build the Container Image

```powershell
# Build the Docker image
docker build -t employee-app:latest .

# Verify image was created
docker images | Select-String "employee-app"
```

**Expected output:**
```
employee-app    latest    abc123def456    2 minutes ago    220MB
```

### Step 4: Test the Container Locally

```powershell
# Run the container
docker run -d `
  --name employee-app-test `
  -p 8080:8080 `
  -e "ConnectionStrings__EmployeeConnection=Server=host.docker.internal,1433;Database=EmployeeDB;User Id=sa;Password=YourStrong!Passw0rd;TrustServerCertificate=true" `
  employee-app:latest

# Check if it's running
docker ps

# View logs
docker logs employee-app-test

# Test the app
Start-Process "http://localhost:8080"
```

**Checkpoint**: Your app should be accessible at http://localhost:8080

---

## Part 2: Docker Compose for Multi-Container Setup (10 minutes)

### Step 1: Create docker-compose.yml

In the project root, create `docker-compose.yml`:

```yaml
version: '3.8'

services:
  sqlserver:
    image: mcr.microsoft.com/mssql/server:2022-latest
    environment:
      - ACCEPT_EULA=Y
      - MSSQL_SA_PASSWORD=YourStrong!Passw0rd
    ports:
      - "1433:1433"
    volumes:
      - sqldata:/var/opt/mssql

  webapp:
    build:
      context: ./src/modern/ModernWebApp
      dockerfile: Dockerfile
    ports:
      - "8080:8080"
    environment:
      - ConnectionStrings__EmployeeConnection=Server=sqlserver;Database=EmployeeDB;User Id=sa;Password=YourStrong!Passw0rd;TrustServerCertificate=true
    depends_on:
      - sqlserver

volumes:
  sqldata:
```

### Step 2: Run with Docker Compose

```powershell
# Stop any running containers
docker stop employee-app-test
docker rm employee-app-test

# Start the stack
docker-compose up -d

# View all services
docker-compose ps

# View logs
docker-compose logs -f webapp
```

### Step 3: Initialize the Database

```powershell
# Wait for SQL Server to be ready
Start-Sleep -Seconds 15

# Initialize database schema
docker exec -i employee-db /opt/mssql-tools18/bin/sqlcmd `
  -S localhost -U sa -P "YourStrong!Passw0rd" -C `
  -Q "$(Get-Content src/legacy/Database/InitialSchema.sql -Raw)"
```

---

## Part 3: Optimize the Container (5 minutes)

### Add .dockerignore

Create `.dockerignore` in the app folder:

```
**/.git
**/.vs
**/.vscode
**/bin
**/obj
**/*.user
**/.dockerignore
**/Dockerfile*
**/.env
**/docker-compose*
**/*.md
```

### Rebuild and Compare

```powershell
# Rebuild with .dockerignore
docker-compose build

# Check image size (should be smaller)
docker images employee-app
```

---

## Part 4: Container Best Practices Discussion

### Security Considerations
- ✅ Don't store secrets in images (use environment variables)
- ✅ Run as non-root user
- ✅ Use minimal base images
- ✅ Scan for vulnerabilities

### Performance Optimizations
- ✅ Multi-stage builds (smaller images)
- ✅ Layer caching (faster builds)
- ✅ .dockerignore (exclude unnecessary files)

### Azure Deployment Options
- **Azure Container Instances** - Simple, serverless containers
- **Azure App Service** - Managed PaaS with container support
- **Azure Container Apps** - Modern microservices platform
- **Azure Kubernetes Service (AKS)** - Full orchestration

---

## Verification Checklist

Before moving to the next lab, verify:

- [ ] Dockerfile builds successfully
- [ ] Container runs and app is accessible at http://localhost:8080
- [ ] Docker Compose starts both SQL Server and app
- [ ] Database schema initializes correctly
- [ ] App can perform CRUD operations
- [ ] Container logs show no errors
- [ ] Image size is reasonable (< 250MB)

---

## Troubleshooting

### Problem: Container won't start
```powershell
# Check logs
docker logs employee-app-test

# Common issue: Database connection
# Solution: Use host.docker.internal instead of localhost
```

### Problem: Cannot connect to database
```powershell
# Verify SQL Server container is running
docker ps | Select-String "sql"

# Test connection from webapp container
docker exec employee-app-test ping sqlserver
```

### Problem: Build fails
```powershell
# Clear Docker cache
docker builder prune

# Rebuild from scratch
docker-compose build --no-cache
```

---

## Next Steps

🎉 **Congratulations!** Your application is now containerized and ready for cloud deployment.

**Next Lab**: [06-azure-deployment.md](06-azure-deployment.md) - Deploy containers to Azure

---

## Workshop Discussion Points

1. **Why containerize?**
   - Consistency across environments
   - Easier deployment and scaling
   - Better resource utilization
   - Cloud-native architecture

2. **Container vs Traditional Deployment**
   - Containers: Portable, lightweight, isolated
   - Traditional: OS-dependent, heavier, shared resources

3. **Real-world scenario:**
   - "How would you handle database migrations in production?"
   - "What about secrets management?"
   - "How do you monitor containerized apps?"

---

## Additional Resources

- [Docker Best Practices](https://docs.docker.com/develop/dev-best-practices/)
- [.NET Container Images](https://hub.docker.com/_/microsoft-dotnet)
- [Azure Container Options](https://azure.microsoft.com/en-us/product-categories/containers/)
