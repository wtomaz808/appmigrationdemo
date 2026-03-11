# Legacy Employee Management System

## 📋 Overview

This is a **legacy ASP.NET MVC 5 application** running on **.NET Framework 4.6.1**, representing a typical on-premises application that requires modernization.

## ⚠️ Legacy Patterns Demonstrated

This application intentionally includes outdated patterns to demonstrate the modernization journey:

### 1. **No Dependency Injection**
```csharp
// ❌ Bad: Direct instantiation
private EmployeeContext db = new EmployeeContext();
```

### 2. **Synchronous Operations**
```csharp
// ❌ Bad: Blocking database calls
var employees = db.Employees.ToList();
```

###3. **Configuration in Web.config**
```xml
<!-- ❌ Bad: Connection strings in XML -->
<connectionStrings>
  <add name="EmployeeConnection" connectionString="..." />
</connectionStrings>
```

### 4. **No Structured Logging**
```csharp
// ❌ Bad: Debug.WriteLine instead of proper logging
System.Diagnostics.Debug.WriteLine($"Employee created: {employee.FullName}");
```

### 5. **Manual Resource Management**
```csharp
// ❌ Bad: Manual disposal
protected override void Dispose(bool disposing)
{
    if (disposing) { db.Dispose(); }
    base.Dispose(disposing);
}
```

### 6. **ViewBag Overuse**
```csharp
// ❌ Bad: Loosely typed ViewBag
ViewBag.Departments = new SelectList(...);
```

## 🛠️ Technology Stack

- **.NET Framework 4.6.1** (Released 2015, out of support)
- **ASP.NET MVC 5.2.7**
- **Entity Framework 6.4.4**
- **SQL Server 2014** (or later)
- **Bootstrap 3.4.1**
- **jQuery 3.4.1**

## 📦 Prerequisites

- Visual Studio 2017 or higher (for .NET Framework 4.6.1 support)
- SQL Server 2014 or higher / SQL Server Express
- IIS Express (included with Visual Studio)

## 🚀 Getting Started

### 1. Setup Database

```powershell
# Navigate to database folder
cd ..\Database

# Run SQL script to create database and schema
sqlcmd -S localhost -i InitialSchema.sql

# Or use SQL Server Management Studio to execute the script
```

### 2. Update Connection String

Edit `Web.config` and update the connection string if needed:

```xml
<connectionStrings>
  <add name="EmployeeConnection" 
       connectionString="Server=localhost;Database=EmployeeDB;Integrated Security=true;" 
       providerName="System.Data.SqlClient" />
</connectionStrings>
```

### 3. Restore NuGet Packages

```powershell
# In Visual Studio: Right-click solution → Restore NuGet Packages

# Or use Package Manager Console:
Update-Package -reinstall
```

### 4. Build and Run

```powershell
# Build the solution
msbuild LegacyWebApp.csproj /t:Build /p:Configuration=Release

# Or press F5 in Visual Studio to run with IIS Express
```

The application will launch at `http://localhost:8080`

## 📁 Project Structure

```
LegacyWebApp/
├── App_Start/
│   └── RouteConfig.cs          # MVC routing configuration
├── Controllers/
│   ├── HomeController.cs       # Home/Dashboard
│   ├── EmployeesController.cs  # Employee CRUD operations
│   └── DepartmentsController.cs# Department management
├── Models/
│   ├── Employee.cs             # Employee entity
│   ├── Department.cs           # Department entity
│   └── EmployeeContext.cs      # EF6 DbContext
├── Views/
│   ├── Home/
│   ├── Employees/
│   ├── Departments/
│   └── Shared/
│       └── _Layout.cshtml      # Master layout
├── Web.config                   # Configuration file
├── Global.asax                  # Application events
└── packages.config              # NuGet packages
```

## 🔍 Features

1. **Employee Management**
   - List all employees
   - Create new employee
   - Edit employee details
   - Delete employee (hard delete)
   - View employee details

2. **Department Management**
   - View departments
   - Department statistics

3. **Dashboard**
   - Total employee count
   - Department statistics
   - Average salary
   - Recent hires

## ⚠️ Known Issues & Limitations

These are **intentional** to demonstrate modernization needs:

- ❌ No unit tests
- ❌ No dependency injection
- ❌ Synchronous database operations
- ❌ No API endpoints
- ❌ Forms authentication (outdated)
- ❌ No caching
- ❌ No pagination for large datasets
- ❌ Potential SQL injection if raw queries are used
- ❌ No containerization support
- ❌ Cannot run on Linux
- ❌ No health check endpoints
- ❌ No structured logging

## 🔄 Modernization Path

See the [Modernization Plan](../../../docs/02-modernization-plan.md) for details on converting this to .NET 8.

**Target improvements:**
- ✅ Migrate to .NET 8
- ✅ Convert to ASP.NET Core MVC
- ✅ Implement dependency injection
- ✅ Add async/await throughout
- ✅ Implement structured logging
- ✅ Add comprehensive unit tests
- ✅ Move to Azure App Service
- ✅ Use Azure SQL Database

## 🐛 Debugging

### Common Issues

**Issue 1: Database Connection Failed**
```
Solution: Verify SQL Server is running and connection string is correct
```

**Issue 2: Assembly Binding Errors**
```
Solution: Restore NuGet packages and rebuild solution
```

**Issue 3: Views Not Found**
```
Solution: Check Build Action for .cshtml files is set to "Content"
```

## 📚 Learn More

- [ASP.NET MVC 5 Documentation](https://docs.microsoft.com/aspnet/mvc/mvc5)
- [Entity Framework 6 Documentation](https://docs.microsoft.com/ef/ef6/)
- [.NET Framework 4.6.1 Documentation](https://docs.microsoft.com/dotnet/framework/)

---

**Note:** This is a demonstration legacy application. Do not use these patterns in new development. See the modernized version in `src/modernized/` for current best practices.
