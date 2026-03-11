# Phase 2: Modernization Plan & Execution Guide

## 🎯 Modernization Overview

This guide walks through converting the legacy .NET Framework 4.6.1 ASP.NET MVC application to a modern .NET 8 ASP.NET Core application, leveraging **GitHub Copilot** throughout the process.

## 🗺️ Modernization Roadmap

```mermaid
graph LR
    A[.NET Framework 4.6.1] --> B[.NET Framework 4.8]
    B --> C[.NET 8]
    D[ASP.NET MVC 5] --> E[ASP.NET Core MVC 8]
    F[EF 6] --> G[EF Core 8]
    H[Web.config] --> I[appsettings.json]
    J[Forms Auth] --> K[ASP.NET Core Identity]
```

## 📝 Step-by-Step Modernization Process

### Step 1: Set Up Modern Project Structure

#### Using GitHub Copilot

**Prompt to Copilot:**
```
Create a new ASP.NET Core MVC project targeting .NET 8 with the following structure:
- Controllers: HomeController, EmployeesController, DepartmentsController
- Models: Employee, Department
- Views for each controller
- Use Entity Framework Core
- Include appsettings.json with connection strings
- Configure dependency injection
```

**Command to execute:**
```powershell
cd src/modernized
dotnet new mvc -n ModernWebApp -f net8.0
cd ModernWebApp
dotnet add package Microsoft.EntityFrameworkCore.SqlServer
dotnet add package Microsoft.EntityFrameworkCore.Tools
dotnet add package Microsoft.AspNetCore.Identity.EntityFrameworkCore
```

### Step 2: Migrate Data Access Layer

#### Converting Entity Framework 6 to EF Core 8

**Legacy Code (EF6):**
```csharp
// Legacy: DbContext in .NET Framework
public class EmployeeContext : DbContext
{
    public EmployeeContext() : base("EmployeeConnection")
    {
    }
    
    public DbSet<Employee> Employees { get; set; }
    public DbSet<Department> Departments { get; set; }
    
    protected override void OnModelCreating(DbModelBuilder modelBuilder)
    {
        modelBuilder.Entity<Employee>()
            .Property(e => e.Salary)
            .HasPrecision(18, 2);
    }
}
```

**Modern Code (EF Core 8):**
```csharp
// Modern: DbContext in .NET 8
public class EmployeeContext : DbContext
{
    public EmployeeContext(DbContextOptions<EmployeeContext> options) 
        : base(options)
    {
    }
    
    public DbSet<Employee> Employees { get; set; }
    public DbSet<Department> Departments { get; set; }
    
    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<Employee>()
            .Property(e => e.Salary)
            .HasPrecision(18, 2);
            
        // Seed data
        modelBuilder.Entity<Department>().HasData(
            new Department { DepartmentId = 1, DepartmentName = "Engineering", Location = "Seattle" },
            new Department { DepartmentId = 2, DepartmentName = "HR", Location = "DC" }
        );
    }
}
```

**Copilot Prompt:**
```
Convert this Entity Framework 6 DbContext to Entity Framework Core 8, 
including proper dependency injection setup and configuration
```

### Step 3: Migrate Controllers

#### Converting ASP.NET MVC Controllers to ASP.NET Core

**Legacy Controller:**
```csharp
public class EmployeesController : Controller
{
    private EmployeeContext db = new EmployeeContext();
    
    // GET: Employees
    public ActionResult Index()
    {
        var employees = db.Employees.Include(e => e.Department).ToList();
        return View(employees);
    }
    
    // GET: Employees/Create
    public ActionResult Create()
    {
        ViewBag.Departments = new SelectList(db.Departments, "DepartmentId", "DepartmentName");
        return View();
    }
    
    [HttpPost]
    [ValidateAntiForgeryToken]
    public ActionResult Create(Employee employee)
    {
        if (ModelState.IsValid)
        {
            db.Employees.Add(employee);
            db.SaveChanges();
            return RedirectToAction("Index");
        }
        return View(employee);
    }
    
    protected override void Dispose(bool disposing)
    {
        if (disposing)
        {
            db.Dispose();
        }
        base.Dispose(disposing);
    }
}
```

**Modern Controller:**
```csharp
public class EmployeesController : Controller
{
    private readonly EmployeeContext _context;
    private readonly ILogger<EmployeesController> _logger;
    
    public EmployeesController(EmployeeContext context, ILogger<EmployeesController> logger)
    {
        _context = context;
        _logger = logger;
    }
    
    // GET: Employees
    public async Task<IActionResult> Index()
    {
        _logger.LogInformation("Fetching all employees");
        var employees = await _context.Employees
            .Include(e => e.Department)
            .AsNoTracking()
            .ToListAsync();
        return View(employees);
    }
    
    // GET: Employees/Create
    public async Task<IActionResult> Create()
    {
        ViewBag.Departments = new SelectList(
            await _context.Departments.ToListAsync(), 
            "DepartmentId", 
            "DepartmentName"
        );
        return View();
    }
    
    [HttpPost]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> Create(Employee employee)
    {
        if (ModelState.IsValid)
        {
            _context.Add(employee);
            await _context.SaveChangesAsync();
            _logger.LogInformation("Created employee {EmployeeId}", employee.EmployeeId);
            return RedirectToAction(nameof(Index));
        }
        return View(employee);
    }
}
```

**Copilot Prompt:**
```
Convert this ASP.NET MVC 5 controller to ASP.NET Core MVC with:
- Constructor dependency injection
- Async/await pattern
- Proper logging with ILogger
- Remove manual disposal (handled by DI container)
```

### Step 4: Convert Configuration Files

#### Web.config → appsettings.json

**Legacy Web.config:**
```xml
<configuration>
  <connectionStrings>
    <add name="EmployeeConnection" 
         connectionString="Server=localhost;Database=EmployeeDB;Integrated Security=true;" 
         providerName="System.Data.SqlClient" />
  </connectionStrings>
  <appSettings>
    <add key="ApplicationName" value="Employee Management System" />
    <add key="MaxPageSize" value="50" />
  </appSettings>
</configuration>
```

**Modern appsettings.json:**
```json
{
  "Logging": {
    "LogLevel": {
      "Default": "Information",
      "Microsoft.AspNetCore": "Warning",
      "Microsoft.EntityFrameworkCore": "Warning"
    }
  },
  "AllowedHosts": "*",
  "ConnectionStrings": {
    "EmployeeConnection": "Server=localhost;Database=EmployeeDB;Integrated Security=true;TrustServerCertificate=true"
  },
  "ApplicationSettings": {
    "ApplicationName": "Employee Management System",
    "MaxPageSize": 50
  }
}
```

**Program.cs Configuration:**
```csharp
var builder = WebApplication.CreateBuilder(args);

// Add services to the container
builder.Services.AddControllersWithViews();

// Configure Entity Framework
builder.Services.AddDbContext<EmployeeContext>(options =>
    options.UseSqlServer(builder.Configuration.GetConnectionString("EmployeeConnection")));

// Add logging
builder.Services.AddLogging(logging =>
{
    logging.AddConsole();
    logging.AddDebug();
    logging.AddApplicationInsights(); // For Azure
});

var app = builder.Build();

// Configure the HTTP request pipeline
if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Home/Error");
    app.UseHsts();
}

app.UseHttpsRedirection();
app.UseStaticFiles();
app.UseRouting();
app.UseAuthorization();

app.MapControllerRoute(
    name: "default",
    pattern: "{controller=Home}/{action=Index}/{id?}");

app.Run();
```

**Copilot Prompt:**
```
Convert this Web.config configuration to appsettings.json and Program.cs 
for .NET 8 minimal hosting model with dependency injection setup
```

### Step 5: Migrate Views

#### Razor Views Updates

**Changes needed:**
- Update `@model` directives with correct namespaces
- Replace `Html.BeginForm()` with Tag Helpers (optional)
- Update scripts references from `~/Scripts/` to `~/js/`
- Update StyleSheet references

**Legacy View:**
```razor
@model IEnumerable<LegacyWebApp.Models.Employee>

@{
    ViewBag.Title = "Employees";
}

<h2>Employees</h2>

@Html.ActionLink("Create New", "Create", null, new { @class = "btn btn-primary" })

<table class="table">
    @foreach (var item in Model)
    {
        <tr>
            <td>@Html.DisplayFor(modelItem => item.FirstName)</td>
            <td>@Html.DisplayFor(modelItem => item.LastName)</td>
            <td>
                @Html.ActionLink("Edit", "Edit", new { id = item.EmployeeId }) |
                @Html.ActionLink("Delete", "Delete", new { id = item.EmployeeId })
            </td>
        </tr>
    }
</table>
```

**Modern View:**
```razor
@model IEnumerable<ModernWebApp.Models.Employee>

@{
    ViewData["Title"] = "Employees";
}

<h2>Employees</h2>

<a asp-action="Create" class="btn btn-primary">Create New</a>

<table class="table">
    <thead>
        <tr>
            <th>First Name</th>
            <th>Last Name</th>
            <th>Department</th>
            <th>Actions</th>
        </tr>
    </thead>
    <tbody>
        @foreach (var item in Model)
        {
            <tr>
                <td>@Html.DisplayFor(modelItem => item.FirstName)</td>
                <td>@Html.DisplayFor(modelItem => item.LastName)</td>
                <td>@Html.DisplayFor(modelItem => item.Department.DepartmentName)</td>
                <td>
                    <a asp-action="Edit" asp-route-id="@item.EmployeeId" class="btn btn-sm btn-warning">Edit</a>
                    <a asp-action="Delete" asp-route-id="@item.EmployeeId" class="btn btn-sm btn-danger">Delete</a>
                </td>
            </tr>
        }
    </tbody>
</table>
```

**Copilot Prompt:**
```
Update these Razor views to use ASP.NET Core tag helpers and modern patterns
```

### Step 6: Implement Modern Patterns

#### Add Repository Pattern (Optional but Recommended)

```csharp
public interface IEmployeeRepository
{
    Task<IEnumerable<Employee>> GetAllAsync();
    Task<Employee> GetByIdAsync(int id);
    Task AddAsync(Employee employee);
    Task UpdateAsync(Employee employee);
    Task DeleteAsync(int id);
}

public class EmployeeRepository : IEmployeeRepository
{
    private readonly EmployeeContext _context;
    
    public EmployeeRepository(EmployeeContext context)
    {
        _context = context;
    }
    
    public async Task<IEnumerable<Employee>> GetAllAsync()
    {
        return await _context.Employees
            .Include(e => e.Department)
            .AsNoTracking()
            .ToListAsync();
    }
    
    // ... other methods
}
```

**Register in Program.cs:**
```csharp
builder.Services.AddScoped<IEmployeeRepository, EmployeeRepository>();
```

### Step 7: Add Modern Features

#### 1. Structured Logging

```csharp
_logger.LogInformation("Fetching employee {EmployeeId} from department {DepartmentId}", 
    employeeId, departmentId);
```

#### 2. Configuration Options Pattern

```csharp
public class ApplicationSettings
{
    public string ApplicationName { get; set; }
    public int MaxPageSize { get; set; }
}

// In Program.cs
builder.Services.Configure<ApplicationSettings>(
    builder.Configuration.GetSection("ApplicationSettings"));
```

#### 3. Health Checks

```csharp
builder.Services.AddHealthChecks()
    .AddDbContextCheck<EmployeeContext>();

app.MapHealthChecks("/health");
```

#### 4. API Versioning (if adding APIs)

```csharp
builder.Services.AddApiVersioning();
```

## 🧪 Testing Strategy

### Unit Tests

```csharp
public class EmployeesControllerTests
{
    [Fact]
    public async Task Index_ReturnsViewWithEmployees()
    {
        // Arrange
        var options = new DbContextOptionsBuilder<EmployeeContext>()
            .UseInMemoryDatabase(databaseName: "TestDb")
            .Options;
            
        using var context = new EmployeeContext(options);
        context.Employees.Add(new Employee { FirstName = "John", LastName = "Doe" });
        await context.SaveChangesAsync();
        
        var logger = new Mock<ILogger<EmployeesController>>();
        var controller = new EmployeesController(context, logger.Object);
        
        // Act
        var result = await controller.Index();
        
        // Assert
        var viewResult = Assert.IsType<ViewResult>(result);
        var model = Assert.IsAssignableFrom<IEnumerable<Employee>>(viewResult.Model);
        Assert.Single(model);
    }
}
```

**Copilot Prompt:**
```
Generate unit tests for this controller using xUnit and Moq, 
including tests for success and error scenarios
```

## ✅ Modernization Checklist

### Code Modernization
- [ ] Convert project files (.csproj)
- [ ] Migrate NuGet packages
- [ ] Update DbContext to EF Core
- [ ] Convert controllers (add DI, async/await)
- [ ] Update views (namespaces, tag helpers)
- [ ] Convert Web.config to appsettings.json
- [ ] Update Global.asax logic to Program.cs
- [ ] Remove System.Web dependencies

### Modern Patterns
- [ ] Implement dependency injection
- [ ] Add structured logging (ILogger)
- [ ] Implement async/await throughout
- [ ] Add repository pattern (optional)
- [ ] Implement options pattern for configuration
- [ ] Add health checks

### Quality & Testing
- [ ] Add unit tests (minimum 70% coverage)
- [ ] Add integration tests
- [ ] Implement error handling middleware
- [ ] Add validation attributes to models
- [ ] Configure CORS (if needed)

### Security
- [ ] Update authentication mechanism
- [ ] Implement HTTPS redirection
- [ ] Add HSTS headers
- [ ] Configure data protection
- [ ] Use Secret Manager for local development
- [ ] Implement rate limiting

### Build & Deploy
- [ ] Test local build (`dotnet build`)
- [ ] Test local run (`dotnet run`)
- [ ] Create Docker file (optional)
- [ ] Verify all dependencies are restored
- [ ] Test database migrations

## 🐛 Common Migration Issues & Solutions

### Issue 1: Missing System.Web References

**Problem:** Code still references `System.Web.HttpContext`

**Solution:**
```csharp
// Legacy
var user = System.Web.HttpContext.Current.User;

// Modern
var user = HttpContext.User; // Access via controller property
```

### Issue 2: ConfigurationManager

**Problem:** `ConfigurationManager.AppSettings["key"]` doesn't exist

**Solution:**
```csharp
// Inject IConfiguration
public class MyController : Controller
{
    private readonly IConfiguration _configuration;
    
    public MyController(IConfiguration configuration)
    {
        _configuration = configuration;
    }
    
    public IActionResult Index()
    {
        var value = _configuration["ApplicationSettings:MaxPageSize"];
        // ...
    }
}
```

### Issue 3: Synchronous to Async

**Problem:** Database calls are synchronous

**Solution:**
```csharp
// Legacy
var employees = db.Employees.ToList();

// Modern
var employees = await _context.Employees.ToListAsync();
```

## 📚 GitHub Copilot Tips for Modernization

### Effective Prompts

1. **Batch Conversion:**
   ```
   Convert all controllers in this folder from ASP.NET MVC to ASP.NET Core 
   with dependency injection and async/await
   ```

2. **Pattern Learning:**
   ```
   Show me the modern .NET 8 equivalent of this .NET Framework code
   ```

3. **Configuration Migration:**
   ```
   Convert this Web.config section to appsettings.json and show how to 
   access it using IConfiguration
   ```

4. **Test Generation:**
   ```
   Generate comprehensive unit tests for this controller with different scenarios
   ```

## 🎯 Success Criteria

- [ ] Application builds without errors on .NET 8
- [ ] All features work identically to legacy version
- [ ] Unit test coverage > 70%
- [ ] No blocking security vulnerabilities
- [ ] Performance equal or better than legacy
- [ ] All configuration externalized
- [ ] Logging implemented throughout

## 🔜 Next Steps

Once local modernization is complete:
1. Test thoroughly in local environment
2. Proceed to [Azure Migration Plan](03-azure-migration-plan.md)
3. Prepare infrastructure scripts
4. Plan database migration

---

**Estimated Time:** 2-3 weeks with GitHub Copilot assistance
