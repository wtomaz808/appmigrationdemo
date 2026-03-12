using System;
using System.Data.Entity;
using System.Linq;
using System.Web.Mvc;
using LegacyWebApp.Models;

namespace LegacyWebApp.Controllers
{
    /// <summary>
    /// Legacy ASP.NET MVC 5 Controller for Department Management
    /// 
    /// NOTE: This demonstrates OLD PATTERNS that need modernization:
    /// 1. Direct DbContext instantiation (no dependency injection)
    /// 2. Synchronous database operations (no async/await)
    /// 3. Manual disposal of DbContext
    /// 4. No logging
    /// </summary>
    public class DepartmentsController : Controller
    {
        // LEGACY PATTERN: Direct instantiation instead of DI
        private EmployeeContext db = new EmployeeContext();

        // GET: Departments
        public ActionResult Index()
        {
            // LEGACY PATTERN: Synchronous query
            var departments = db.Departments.ToList();
            return View(departments);
        }

        // GET: Departments/Details/5
        public ActionResult Details(int? id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(System.Net.HttpStatusCode.BadRequest);
            }

            // LEGACY PATTERN: Synchronous database call with related data
            Department department = db.Departments
                .Include(d => d.Employees)
                .FirstOrDefault(d => d.DepartmentId == id);
            
            if (department == null)
            {
                return HttpNotFound();
            }

            return View(department);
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
