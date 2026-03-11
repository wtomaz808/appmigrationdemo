-- =====================================================
-- Employee Management System - Initial Schema
-- Database: EmployeeDB
-- Target: SQL Server 2014+
-- =====================================================

USE master;
GO

-- Create database if it doesn't exist
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'EmployeeDB')
BEGIN
    CREATE DATABASE EmployeeDB;
    PRINT 'Database EmployeeDB created successfully.';
END
ELSE
BEGIN
    PRINT 'Database EmployeeDB already exists.';
END
GO

USE EmployeeDB;
GO

-- =====================================================
-- Create Tables
-- =====================================================

-- Departments Table
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Departments')
BEGIN
    CREATE TABLE Departments (
        DepartmentId INT PRIMARY KEY IDENTITY(1,1),
        DepartmentName NVARCHAR(100) NOT NULL,
        Location NVARCHAR(100) NULL,
        CreatedDate DATETIME DEFAULT GETDATE(),
        ModifiedDate DATETIME DEFAULT GETDATE()
    );
    PRINT 'Table Departments created successfully.';
END
GO

-- Employees Table
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Employees')
BEGIN
    CREATE TABLE Employees (
        EmployeeId INT PRIMARY KEY IDENTITY(1,1),
        FirstName NVARCHAR(50) NOT NULL,
        LastName NVARCHAR(50) NOT NULL,
        Email NVARCHAR(100) NOT NULL UNIQUE,
        DepartmentId INT NOT NULL,
        HireDate DATE NOT NULL,
        Salary DECIMAL(18,2) NOT NULL,
        IsActive BIT DEFAULT 1,
        CreatedDate DATETIME DEFAULT GETDATE(),
        ModifiedDate DATETIME DEFAULT GETDATE(),
        CONSTRAINT FK_Employees_Departments FOREIGN KEY (DepartmentId) 
            REFERENCES Departments(DepartmentId)
    );
    PRINT 'Table Employees created successfully.';
END
GO

-- Audit Log Table
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'AuditLog')
BEGIN
    CREATE TABLE AuditLog (
        LogId INT PRIMARY KEY IDENTITY(1,1),
        Action NVARCHAR(50) NOT NULL,
        TableName NVARCHAR(50) NOT NULL,
        RecordId INT NOT NULL,
        UserId NVARCHAR(100) NULL,
        Timestamp DATETIME DEFAULT GETDATE(),
        OldValue NVARCHAR(MAX) NULL,
        NewValue NVARCHAR(MAX) NULL
    );
    PRINT 'Table AuditLog created successfully.';
END
GO

-- =====================================================
-- Create Indexes
-- =====================================================

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_Employees_DepartmentId')
BEGIN
    CREATE INDEX IX_Employees_DepartmentId ON Employees(DepartmentId);
    PRINT 'Index IX_Employees_DepartmentId created.';
END
GO

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_Employees_Email')
BEGIN
    CREATE INDEX IX_Employees_Email ON Employees(Email);
    PRINT 'Index IX_Employees_Email created.';
END
GO

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_AuditLog_Timestamp')
BEGIN
    CREATE INDEX IX_AuditLog_Timestamp ON AuditLog(Timestamp);
    PRINT 'Index IX_AuditLog_Timestamp created.';
END
GO

-- =====================================================
-- Seed Data
-- =====================================================

-- Insert Departments
IF NOT EXISTS (SELECT * FROM Departments)
BEGIN
    SET IDENTITY_INSERT Departments ON;
    
    INSERT INTO Departments (DepartmentId, DepartmentName, Location) VALUES
    (1, 'Engineering', 'Seattle, WA'),
    (2, 'Human Resources', 'Washington, DC'),
    (3, 'Finance', 'New York, NY'),
    (4, 'Operations', 'Austin, TX'),
    (5, 'Sales', 'San Francisco, CA');
    
    SET IDENTITY_INSERT Departments OFF;
    PRINT 'Department seed data inserted.';
END
GO

-- Insert Employees
IF NOT EXISTS (SELECT * FROM Employees)
BEGIN
    SET IDENTITY_INSERT Employees ON;
    
    INSERT INTO Employees (EmployeeId, FirstName, LastName, Email, DepartmentId, HireDate, Salary, IsActive) VALUES
    (1, 'John', 'Doe', 'john.doe@agency.gov', 1, '2020-01-15', 95000.00, 1),
    (2, 'Jane', 'Smith', 'jane.smith@agency.gov', 1, '2020-03-20', 98000.00, 1),
    (3, 'Robert', 'Johnson', 'robert.johnson@agency.gov', 2, '2019-06-10', 75000.00, 1),
    (4, 'Emily', 'Williams', 'emily.williams@agency.gov', 3, '2021-02-01', 88000.00, 1),
    (5, 'Michael', 'Brown', 'michael.brown@agency.gov', 1, '2018-11-05', 105000.00, 1),
    (6, 'Sarah', 'Davis', 'sarah.davis@agency.gov', 4, '2020-07-22', 72000.00, 1),
    (7, 'David', 'Miller', 'david.miller@agency.gov', 5, '2019-09-15', 85000.00, 1),
    (8, 'Jennifer', 'Wilson', 'jennifer.wilson@agency.gov', 2, '2021-04-12', 71000.00, 1),
    (9, 'James', 'Moore', 'james.moore@agency.gov', 3, '2020-10-30', 92000.00, 1),
    (10, 'Linda', 'Taylor', 'linda.taylor@agency.gov', 1, '2019-12-18', 97000.00, 1);
    
    SET IDENTITY_INSERT Employees OFF;
    PRINT 'Employee seed data inserted.';
END
GO

-- =====================================================
-- Create Stored Procedures
-- =====================================================

-- Procedure: Get Employees by Department
IF EXISTS (SELECT * FROM sys.procedures WHERE name = 'sp_GetEmployeesByDepartment')
    DROP PROCEDURE sp_GetEmployeesByDepartment;
GO

CREATE PROCEDURE sp_GetEmployeesByDepartment
    @DepartmentId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        e.EmployeeId,
        e.FirstName,
        e.LastName,
        e.Email,
        e.DepartmentId,
        d.DepartmentName,
        e.HireDate,
        e.Salary,
        e.IsActive
    FROM Employees e
    INNER JOIN Departments d ON e.DepartmentId = d.DepartmentId
    WHERE e.DepartmentId = @DepartmentId
        AND e.IsActive = 1
    ORDER BY e.LastName, e.FirstName;
END
GO

-- Procedure: Get Employee Statistics
IF EXISTS (SELECT * FROM sys.procedures WHERE name = 'sp_GetEmployeeStatistics')
    DROP PROCEDURE sp_GetEmployeeStatistics;
GO

CREATE PROCEDURE sp_GetEmployeeStatistics
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        d.DepartmentName,
        COUNT(e.EmployeeId) AS EmployeeCount,
        AVG(e.Salary) AS AverageSalary,
        MIN(e.HireDate) AS OldestHireDate,
        MAX(e.HireDate) AS NewestHireDate
    FROM Departments d
    LEFT JOIN Employees e ON d.DepartmentId = e.DepartmentId AND e.IsActive = 1
    GROUP BY d.DepartmentId, d.DepartmentName
    ORDER BY d.DepartmentName;
END
GO

-- Procedure: Insert Employee
IF EXISTS (SELECT * FROM sys.procedures WHERE name = 'sp_InsertEmployee')
    DROP PROCEDURE sp_InsertEmployee;
GO

CREATE PROCEDURE sp_InsertEmployee
    @FirstName NVARCHAR(50),
    @LastName NVARCHAR(50),
    @Email NVARCHAR(100),
    @DepartmentId INT,
    @HireDate DATE,
    @Salary DECIMAL(18,2),
    @UserId NVARCHAR(100),
    @NewEmployeeId INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    
    BEGIN TRY
        -- Insert employee
        INSERT INTO Employees (FirstName, LastName, Email, DepartmentId, HireDate, Salary)
        VALUES (@FirstName, @LastName, @Email, @DepartmentId, @HireDate, @Salary);
        
        SET @NewEmployeeId = SCOPE_IDENTITY();
        
        -- Log action
        INSERT INTO AuditLog (Action, TableName, RecordId, UserId, NewValue)
        VALUES ('INSERT', 'Employees', @NewEmployeeId, @UserId, 
                'New employee: ' + @FirstName + ' ' + @LastName);
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- Procedure: Update Employee
IF EXISTS (SELECT * FROM sys.procedures WHERE name = 'sp_UpdateEmployee')
    DROP PROCEDURE sp_UpdateEmployee;
GO

CREATE PROCEDURE sp_UpdateEmployee
    @EmployeeId INT,
    @FirstName NVARCHAR(50),
    @LastName NVARCHAR(50),
    @Email NVARCHAR(100),
    @DepartmentId INT,
    @Salary DECIMAL(18,2),
    @UserId NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    
    BEGIN TRY
        DECLARE @OldValue NVARCHAR(MAX);
        
        -- Get old values
        SELECT @OldValue = FirstName + ' ' + LastName + ', ' + Email
        FROM Employees WHERE EmployeeId = @EmployeeId;
        
        -- Update employee
        UPDATE Employees
        SET FirstName = @FirstName,
            LastName = @LastName,
            Email = @Email,
            DepartmentId = @DepartmentId,
            Salary = @Salary,
            ModifiedDate = GETDATE()
        WHERE EmployeeId = @EmployeeId;
        
        -- Log action
        INSERT INTO AuditLog (Action, TableName, RecordId, UserId, OldValue, NewValue)
        VALUES ('UPDATE', 'Employees', @EmployeeId, @UserId, @OldValue,
                @FirstName + ' ' + @LastName + ', ' + @Email);
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- Procedure: Delete Employee (Soft Delete)
IF EXISTS (SELECT * FROM sys.procedures WHERE name = 'sp_DeleteEmployee')
    DROP PROCEDURE sp_DeleteEmployee;
GO

CREATE PROCEDURE sp_DeleteEmployee
    @EmployeeId INT,
    @UserId NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    
    BEGIN TRY
        DECLARE @OldValue NVARCHAR(MAX);
        
        -- Get old values
        SELECT @OldValue = FirstName + ' ' + LastName
        FROM Employees WHERE EmployeeId = @EmployeeId;
        
        -- Soft delete employee
        UPDATE Employees
        SET IsActive = 0,
            ModifiedDate = GETDATE()
        WHERE EmployeeId = @EmployeeId;
        
        -- Log action
        INSERT INTO AuditLog (Action, TableName, RecordId, UserId, OldValue)
        VALUES ('DELETE', 'Employees', @EmployeeId, @UserId, @OldValue);
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- =====================================================
-- Create Views
-- =====================================================

IF EXISTS (SELECT * FROM sys.views WHERE name = 'vw_ActiveEmployees')
    DROP VIEW vw_ActiveEmployees;
GO

CREATE VIEW vw_ActiveEmployees
AS
SELECT 
    e.EmployeeId,
    e.FirstName,
    e.LastName,
    e.Email,
    d.DepartmentId,
    d.DepartmentName,
    d.Location AS DepartmentLocation,
    e.HireDate,
    e.Salary,
    DATEDIFF(YEAR, e.HireDate, GETDATE()) AS YearsOfService
FROM Employees e
INNER JOIN Departments d ON e.DepartmentId = d.DepartmentId
WHERE e.IsActive = 1;
GO

-- =====================================================
-- Grant Permissions (optional - adjust as needed)
-- =====================================================

-- Example: Grant permissions to a specific user/role
-- GRANT SELECT, INSERT, UPDATE, DELETE ON Employees TO [YourAppUser];
-- GRANT SELECT, INSERT, UPDATE, DELETE ON Departments TO [YourAppUser];
-- GRANT EXECUTE ON sp_GetEmployeesByDepartment TO [YourAppUser];

PRINT 'Database schema created successfully!';
PRINT 'Sample data has been inserted.';
PRINT 'Stored procedures and views are ready.';
GO

-- =====================================================
-- Verification Queries
-- =====================================================

PRINT '=================================================';
PRINT 'Database Setup Verification';
PRINT '=================================================';

SELECT 'Departments' AS TableName, COUNT(*) AS RecordCount FROM Departments
UNION ALL
SELECT 'Employees', COUNT(*) FROM Employees
UNION ALL
SELECT 'AuditLog', COUNT(*) FROM AuditLog;

PRINT '';
PRINT 'Stored Procedures:';
SELECT name FROM sys.procedures WHERE name LIKE 'sp_%' ORDER BY name;

PRINT '';
PRINT 'Views:';
SELECT name FROM sys.views WHERE name LIKE 'vw_%' ORDER BY name;

GO
