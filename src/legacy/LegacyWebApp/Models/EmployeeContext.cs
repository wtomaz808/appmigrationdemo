using System.Data.Entity;

namespace LegacyWebApp.Models
{
    /// <summary>
    /// Legacy Entity Framework 6 DbContext 
    /// NOTE: This demonstrates old patterns that need modernization:
    /// - No dependency injection for connection string
    /// - Uses base constructor with connection string name from Web.config
    /// - Direct instantiation in controllers (not injected)
    /// - DbModelBuilder instead of ModelBuilder
    /// </summary>
    public class EmployeeContext : DbContext
    {
        // Legacy pattern: parameterless constructor that reads from Web.config
        public EmployeeContext() : base("EmployeeConnection")
        {
            // Legacy pattern: Disable lazy loading in old applications
            // this.Configuration.LazyLoadingEnabled = false;
            
            // Legacy pattern: Disable proxy creation
            // this.Configuration.ProxyCreationEnabled = false;
        }

        public DbSet<Employee> Employees { get; set; }
        
        public DbSet<Department> Departments { get; set; }

        /// <summary>
        /// Legacy OnModelCreating using DbModelBuilder
        /// Modern version uses ModelBuilder
        /// </summary>
        protected override void OnModelCreating(DbModelBuilder modelBuilder)
        {
            // Configure Employee entity
            modelBuilder.Entity<Employee>()
                .ToTable("Employees")
                .HasKey(e => e.EmployeeId);

            modelBuilder.Entity<Employee>()
                .Property(e => e.FirstName)
                .IsRequired()
                .HasMaxLength(50);

            modelBuilder.Entity<Employee>()
                .Property(e => e.LastName)
                .IsRequired()
                .HasMaxLength(50);

            modelBuilder.Entity<Employee>()
                .Property(e => e.Email)
                .IsRequired()
                .HasMaxLength(100);

            modelBuilder.Entity<Employee>()
                .Property(e => e.Salary)
                .HasPrecision(18, 2);

            // Legacy way to configure relationships
            modelBuilder.Entity<Employee>()
                .HasRequired(e => e.Department)
                .WithMany(d => d.Employees)
                .HasForeignKey(e => e.DepartmentId)
                .WillCascadeOnDelete(false);

            // Configure Department entity
            modelBuilder.Entity<Department>()
                .ToTable("Departments")
                .HasKey(d => d.DepartmentId);

            modelBuilder.Entity<Department>()
                .Property(d => d.DepartmentName)
                .IsRequired()
                .HasMaxLength(100);

            modelBuilder.Entity<Department>()
                .Property(d => d.Location)
                .HasMaxLength(100);

            base.OnModelCreating(modelBuilder);
        }
    }
}
