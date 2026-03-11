using System;
using System.Linq;
using System.Web.Mvc;
using LegacyWebApp.Models;

namespace LegacyWebApp.Controllers
{
    /// <summary>
    /// Legacy Home Controller - ASP.NET MVC 5
    /// </summary>
    public class HomeController : Controller
    {
        // LEGACY PATTERN: Direct DbContext instantiation
        private EmployeeContext db = new EmployeeContext();

        public ActionResult Index()
        {
            // Dashboard with statistics
            try
            {
                var totalEmployees = db.Employees.Count(e => e.IsActive);
                var totalDepartments = db.Departments.Count();
                var averageSalary = db.Employees.Where(e => e.IsActive).Average(e => (decimal?)e.Salary) ?? 0;
                var recentHires = db.Employees
                    .Where(e => e.IsActive)
                    .OrderByDescending(e => e.HireDate)
                    .Take(5)
                    .ToList();

                // LEGACY PATTERN: Using ViewBag for data
                ViewBag.TotalEmployees = totalEmployees;
                ViewBag.TotalDepartments = totalDepartments;
                ViewBag.AverageSalary = averageSalary;
                ViewBag.RecentHires = recentHires;

                return View();
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error loading dashboard: {ex.Message}");
                ViewBag.ErrorMessage = "Unable to load dashboard data.";
                return View();
            }
        }

        public ActionResult About()
        {
            ViewBag.Message = "Employee Management System - Legacy .NET Framework 4.6.1";
            return View();
        }

        public ActionResult Contact()
        {
            ViewBag.Message = "Contact page for Employee Management System";
            return View();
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
}
