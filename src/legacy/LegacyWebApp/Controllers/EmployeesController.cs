using System;
using System.Data.Entity;
using System.Linq;
using System.Web.Mvc;
using LegacyWebApp.Models;

namespace LegacyWebApp.Controllers
{
    /// <summary>
    /// Legacy ASP.NET MVC 5 Controller for Employee Management
    /// 
    /// NOTE: This demonstrates OLD PATTERNS that need modernization:
    /// 1. Direct DbContext instantiation (no dependency injection)
    /// 2. Synchronous database operations (no async/await)
    /// 3. Manual disposal of DbContext
    /// 4. No logging
    /// 5. Tight coupling to Entity Framework
    /// 6. Uses ViewBag for data passing
    /// </summary>
    public class EmployeesController : Controller
    {
        // LEGACY PATTERN: Direct instantiation instead of DI
        private EmployeeContext db = new EmployeeContext();

        // GET: Employees
        public ActionResult Index()
        {
            // LEGACY PATTERN: Synchronous query, potential N+1 problem
            var employees = db.Employees.Include(e => e.Department).ToList();
            
            // Could be vulnerable to performance issues with large datasets
            // No pagination implemented
            return View(employees);
        }

        // GET: Employees/Details/5
        public ActionResult Details(int? id)
        {
            if (id == null)
            {
                // LEGACY PATTERN: Using HttpStatusCodeResult
                return new HttpStatusCodeResult(System.Net.HttpStatusCode.BadRequest);
            }

            // LEGACY PATTERN: Synchronous database call
            Employee employee = db.Employees.Find(id);
            
            if (employee == null)
            {
                return HttpNotFound();
            }

            return View(employee);
        }

        // GET: Employees/Create
        public ActionResult Create()
        {
            // LEGACY PATTERN: Using ViewBag instead of strongly typed view model
            ViewBag.Departments = new SelectList(db.Departments, "DepartmentId", "DepartmentName");
            return View();
        }

        // POST: Employees/Create
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create([Bind(Include = "FirstName,LastName,Email,DepartmentId,HireDate,Salary")] Employee employee)
        {
            // LEGACY PATTERN: Server-side validation only
            if (ModelState.IsValid)
            {
                try
                {
                    employee.CreatedDate = DateTime.Now;
                    employee.ModifiedDate = DateTime.Now;
                    employee.IsActive = true;

                    // LEGACY PATTERN: Synchronous save
                    db.Employees.Add(employee);
                    db.SaveChanges();

                    // LEGACY PATTERN: Basic debugging output instead of logging
                    System.Diagnostics.Debug.WriteLine($"Employee created: {employee.FullName}");

                    // LEGACY PATTERN: TempData for success messages
                    TempData["SuccessMessage"] = "Employee created successfully!";
                    
                    return RedirectToAction("Index");
                }
                catch (Exception ex)
                {
                    // LEGACY PATTERN: Poor error handling
                    System.Diagnostics.Debug.WriteLine($"Error creating employee: {ex.Message}");
                    ModelState.AddModelError("", "Unable to save employee. Please try again.");
                }
            }

            // Reload departments if validation fails
            ViewBag.Departments = new SelectList(db.Departments, "DepartmentId", "DepartmentName", employee.DepartmentId);
            return View(employee);
        }

        // GET: Employees/Edit/5
        public ActionResult Edit(int? id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(System.Net.HttpStatusCode.BadRequest);
            }

            // LEGACY PATTERN: Synchronous Find
            Employee employee = db.Employees.Find(id);
            
            if (employee == null)
            {
                return HttpNotFound();
            }

            ViewBag.Departments = new SelectList(db.Departments, "DepartmentId", "DepartmentName", employee.DepartmentId);
            return View(employee);
        }

        // POST: Employees/Edit/5
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit([Bind(Include = "EmployeeId,FirstName,LastName,Email,DepartmentId,HireDate,Salary,IsActive,CreatedDate")] Employee employee)
        {
            if (ModelState.IsValid)
            {
                try
                {
                    employee.ModifiedDate = DateTime.Now;
                    
                    // LEGACY PATTERN: Manual state management
                    db.Entry(employee).State = EntityState.Modified;
                    db.SaveChanges();

                    System.Diagnostics.Debug.WriteLine($"Employee updated: {employee.FullName}");
                    TempData["SuccessMessage"] = "Employee updated successfully!";
                    
                    return RedirectToAction("Index");
                }
                catch (Exception ex)
                {
                    System.Diagnostics.Debug.WriteLine($"Error updating employee: {ex.Message}");
                    ModelState.AddModelError("", "Unable to update employee. Please try again.");
                }
            }

            ViewBag.Departments = new SelectList(db.Departments, "DepartmentId", "DepartmentName", employee.DepartmentId);
            return View(employee);
        }

        // GET: Employees/Delete/5
        public ActionResult Delete(int? id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(System.Net.HttpStatusCode.BadRequest);
            }

            Employee employee = db.Employees.Include(e => e.Department).FirstOrDefault(e => e.EmployeeId == id);
            
            if (employee == null)
            {
                return HttpNotFound();
            }

            return View(employee);
        }

        // POST: Employees/Delete/5
        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public ActionResult DeleteConfirmed(int id)
        {
            try
            {
                Employee employee = db.Employees.Find(id);
                
                if (employee != null)
                {
                    // LEGACY PATTERN: Hard delete instead of soft delete
                    // Better practice would be to set IsActive = false
                    db.Employees.Remove(employee);
                    db.SaveChanges();

                    System.Diagnostics.Debug.WriteLine($"Employee deleted: {employee.FullName}");
                    TempData["SuccessMessage"] = "Employee deleted successfully!";
                }
                
                return RedirectToAction("Index");
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error deleting employee: {ex.Message}");
                TempData["ErrorMessage"] = "Unable to delete employee. They may have related records.";
                return RedirectToAction("Delete", new { id = id });
            }
        }

        // LEGACY PATTERN: Manual disposal of DbContext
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
