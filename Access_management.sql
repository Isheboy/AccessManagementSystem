-- Assignment: Complete Database Management System
-- Use Case: Access Control Management System
-- Author: Ishengoma Kakwezi
-- Date: 2025-09-22

-- =====================================================
-- 1. CREATE DATABASE STATEMENT
-- =====================================================
CREATE DATABASE IF NOT EXISTS AccessControlDB;
USE AccessControlDB;

-- =====================================================
-- 2. CREATE TABLE STATEMENTS
-- =====================================================

-- Users Table - Stores user information
CREATE TABLE Users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    phone VARCHAR(20),
    status ENUM('active', 'inactive', 'suspended') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Departments Table - Organizational structure
CREATE TABLE Departments (
    department_id INT AUTO_INCREMENT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    manager_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_dept_manager FOREIGN KEY (manager_id) REFERENCES Users(user_id) ON DELETE SET NULL
);

-- Roles Table - Define different user roles
CREATE TABLE Roles (
    role_id INT AUTO_INCREMENT PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT,
    department_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_role_department FOREIGN KEY (department_id) REFERENCES Departments(department_id) ON DELETE SET NULL
);

-- Resources Table - System resources that need access control
CREATE TABLE Resources (
    resource_id INT AUTO_INCREMENT PRIMARY KEY,
    resource_name VARCHAR(100) NOT NULL,
    resource_type ENUM('file', 'database', 'application', 'api', 'system') NOT NULL,
    resource_path VARCHAR(255),
    description TEXT,
    owner_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_resource_owner FOREIGN KEY (owner_id) REFERENCES Users(user_id) ON DELETE SET NULL
);

-- Permissions Table - Define what actions can be performed
CREATE TABLE Permissions (
    permission_id INT AUTO_INCREMENT PRIMARY KEY,
    permission_name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT,
    permission_type ENUM('read', 'write', 'execute', 'delete', 'admin') NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- User Profiles Table - One-to-One relationship with Users
CREATE TABLE UserProfiles (
    profile_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL UNIQUE,
    bio TEXT,
    profile_picture VARCHAR(255),
    address TEXT,
    date_of_birth DATE,
    emergency_contact VARCHAR(100),
    CONSTRAINT fk_profile_user FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE
);

-- =====================================================
-- 3. RELATIONSHIP CONSTRAINT TABLES
-- =====================================================

-- UserRoles Table - Many-to-Many: Users can have multiple roles
CREATE TABLE UserRoles (
    user_id INT NOT NULL,
    role_id INT NOT NULL,
    assigned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    assigned_by INT,
    PRIMARY KEY (user_id, role_id),
    CONSTRAINT fk_ur_user FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    CONSTRAINT fk_ur_role FOREIGN KEY (role_id) REFERENCES Roles(role_id) ON DELETE CASCADE,
    CONSTRAINT fk_ur_assigned_by FOREIGN KEY (assigned_by) REFERENCES Users(user_id) ON DELETE SET NULL
);

-- RolePermissions Table - Many-to-Many: Roles can have multiple permissions
CREATE TABLE RolePermissions (
    role_id INT NOT NULL,
    permission_id INT NOT NULL,
    granted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    granted_by INT,
    PRIMARY KEY (role_id, permission_id),
    CONSTRAINT fk_rp_role FOREIGN KEY (role_id) REFERENCES Roles(role_id) ON DELETE CASCADE,
    CONSTRAINT fk_rp_permission FOREIGN KEY (permission_id) REFERENCES Permissions(permission_id) ON DELETE CASCADE,
    CONSTRAINT fk_rp_granted_by FOREIGN KEY (granted_by) REFERENCES Users(user_id) ON DELETE SET NULL
);

-- ResourcePermissions Table - Many-to-Many: Resources can have different permission requirements
CREATE TABLE ResourcePermissions (
    resource_id INT NOT NULL,
    permission_id INT NOT NULL,
    required BOOLEAN DEFAULT TRUE,
    PRIMARY KEY (resource_id, permission_id),
    CONSTRAINT fk_resp_resource FOREIGN KEY (resource_id) REFERENCES Resources(resource_id) ON DELETE CASCADE,
    CONSTRAINT fk_resp_permission FOREIGN KEY (permission_id) REFERENCES Permissions(permission_id) ON DELETE CASCADE
);

-- UserDepartments Table - Many-to-Many: Users can belong to multiple departments
CREATE TABLE UserDepartments (
    user_id INT NOT NULL,
    department_id INT NOT NULL,
    joined_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, department_id),
    CONSTRAINT fk_ud_user FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    CONSTRAINT fk_ud_department FOREIGN KEY (department_id) REFERENCES Departments(department_id) ON DELETE CASCADE
);

-- =====================================================
-- 4. ACCESS CONTROL AND AUDIT TABLES
-- =====================================================

-- AccessRequests Table - Track access requests
CREATE TABLE AccessRequests (
    request_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    resource_id INT NOT NULL,
    permission_id INT NOT NULL,
    request_reason TEXT,
    status ENUM('pending', 'approved', 'denied', 'expired') DEFAULT 'pending',
    requested_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    reviewed_at TIMESTAMP NULL,
    reviewed_by INT,
    expiry_date DATE,
    CONSTRAINT fk_ar_user FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    CONSTRAINT fk_ar_resource FOREIGN KEY (resource_id) REFERENCES Resources(resource_id) ON DELETE CASCADE,
    CONSTRAINT fk_ar_permission FOREIGN KEY (permission_id) REFERENCES Permissions(permission_id) ON DELETE CASCADE,
    CONSTRAINT fk_ar_reviewer FOREIGN KEY (reviewed_by) REFERENCES Users(user_id) ON DELETE SET NULL
);

-- AccessLogs Table - Audit trail for all access attempts
CREATE TABLE AccessLogs (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    resource_id INT,
    permission_id INT,
    access_type ENUM('granted', 'denied', 'attempted') NOT NULL,
    ip_address VARCHAR(45),
    user_agent TEXT,
    access_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    details TEXT,
    CONSTRAINT fk_al_user FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE SET NULL,
    CONSTRAINT fk_al_resource FOREIGN KEY (resource_id) REFERENCES Resources(resource_id) ON DELETE SET NULL,
    CONSTRAINT fk_al_permission FOREIGN KEY (permission_id) REFERENCES Permissions(permission_id) ON DELETE SET NULL
);

-- Sessions Table - Track user login sessions
CREATE TABLE Sessions (
    session_id VARCHAR(128) PRIMARY KEY,
    user_id INT NOT NULL,
    ip_address VARCHAR(45),
    user_agent TEXT,
    login_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_activity TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    logout_time TIMESTAMP NULL,
    status ENUM('active', 'expired', 'terminated') DEFAULT 'active',
    CONSTRAINT fk_session_user FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE
);

-- =====================================================
-- 5. INDEXES FOR PERFORMANCE
-- =====================================================

-- Create indexes for frequently queried columns
CREATE INDEX idx_users_email ON Users(email);
CREATE INDEX idx_users_username ON Users(username);
CREATE INDEX idx_users_status ON Users(status);
CREATE INDEX idx_access_logs_timestamp ON AccessLogs(access_timestamp);
CREATE INDEX idx_access_logs_user ON AccessLogs(user_id);
CREATE INDEX idx_sessions_user ON Sessions(user_id);
CREATE INDEX idx_sessions_status ON Sessions(status);

-- =====================================================
-- 6. SAMPLE DATA INSERTION
-- =====================================================

-- Insert sample departments
INSERT INTO Departments (department_name, description) VALUES
('Information Technology', 'Manages all IT infrastructure and software development'),
('Human Resources', 'Handles employee relations and organizational development'),
('Finance', 'Manages financial operations and budgeting'),
('Security', 'Responsible for physical and digital security');

-- Insert sample users
INSERT INTO Users (username, email, password_hash, first_name, last_name, phone, status) VALUES
('admin', 'admin@company.com', 'hashed_password_1', 'John', 'Admin', '+1234567890', 'active'),
('jsmith', 'john.smith@company.com', 'hashed_password_2', 'John', 'Smith', '+1234567891', 'active'),
('mjohnson', 'mary.johnson@company.com', 'hashed_password_3', 'Mary', 'Johnson', '+1234567892', 'active'),
('rbrown', 'robert.brown@company.com', 'hashed_password_4', 'Robert', 'Brown', '+1234567893', 'active'),
('skumar', 'sarah.kumar@company.com', 'hashed_password_5', 'Sarah', 'Kumar', '+1234567894', 'active');

-- Update departments with managers
UPDATE Departments SET manager_id = 1 WHERE department_name = 'Information Technology';
UPDATE Departments SET manager_id = 3 WHERE department_name = 'Human Resources';
UPDATE Departments SET manager_id = 4 WHERE department_name = 'Finance';
UPDATE Departments SET manager_id = 5 WHERE department_name = 'Security';

-- Insert sample roles
INSERT INTO Roles (role_name, description, department_id) VALUES
('System Administrator', 'Full system access and management', 1),
('Developer', 'Software development and testing access', 1),
('HR Manager', 'Human resources management access', 2),
('Financial Analyst', 'Financial data analysis access', 3),
('Security Officer', 'Security monitoring and incident response', 4),
('Employee', 'Basic employee access rights', NULL);

-- Insert sample permissions
INSERT INTO Permissions (permission_name, description, permission_type) VALUES
('READ_USER_DATA', 'Permission to read user information', 'read'),
('WRITE_USER_DATA', 'Permission to modify user information', 'write'),
('DELETE_USER_DATA', 'Permission to delete user information', 'delete'),
('READ_FINANCIAL_DATA', 'Permission to read financial information', 'read'),
('WRITE_FINANCIAL_DATA', 'Permission to modify financial information', 'write'),
('ADMIN_SYSTEM', 'Full administrative access', 'admin'),
('READ_AUDIT_LOGS', 'Permission to read system audit logs', 'read'),
('EXECUTE_REPORTS', 'Permission to execute system reports', 'execute');

-- Insert sample resources
INSERT INTO Resources (resource_name, resource_type, resource_path, description, owner_id) VALUES
('User Database', 'database', '/db/users', 'Main user information database', 1),
('Financial System', 'application', '/apps/finance', 'Financial management application', 4),
('HR Portal', 'application', '/apps/hr', 'Human resources portal', 3),
('Security Dashboard', 'application', '/apps/security', 'Security monitoring dashboard', 5),
('Employee Files', 'file', '/files/employees', 'Employee document storage', 3),
('Audit API', 'api', '/api/audit', 'System audit trail API', 1);

-- Insert user profiles
INSERT INTO UserProfiles (user_id, bio, address, date_of_birth, emergency_contact) VALUES
(1, 'System administrator with 10+ years experience', '123 Tech Street, Silicon Valley', '1985-05-15', 'Jane Admin: +1234567800'),
(2, 'Full-stack developer specializing in web applications', '456 Code Avenue, Tech City', '1990-08-22', 'Susan Smith: +1234567801'),
(3, 'HR manager with expertise in organizational development', '789 People Street, HR Town', '1988-03-10', 'Mike Johnson: +1234567802'),
(4, 'Financial analyst with CPA certification', '321 Money Lane, Finance District', '1987-11-30', 'Lisa Brown: +1234567803'),
(5, 'Security specialist with cybersecurity background', '654 Shield Road, Security Zone', '1992-01-18', 'Tom Kumar: +1234567804');

-- Assign users to roles
INSERT INTO UserRoles (user_id, role_id, assigned_by) VALUES
(1, 1, 1), -- Admin as System Administrator
(2, 2, 1), -- John Smith as Developer
(3, 3, 1), -- Mary Johnson as HR Manager
(4, 4, 1), -- Robert Brown as Financial Analyst
(5, 5, 1), -- Sarah Kumar as Security Officer
(2, 6, 1), -- John Smith also has Employee role
(3, 6, 1), -- Mary Johnson also has Employee role
(4, 6, 1), -- Robert Brown also has Employee role
(5, 6, 1); -- Sarah Kumar also has Employee role

-- Assign permissions to roles
INSERT INTO RolePermissions (role_id, permission_id, granted_by) VALUES
-- System Administrator permissions
(1, 1, 1), (1, 2, 1), (1, 3, 1), (1, 4, 1), (1, 5, 1), (1, 6, 1), (1, 7, 1), (1, 8, 1),
-- Developer permissions
(2, 1, 1), (2, 2, 1), (2, 7, 1), (2, 8, 1),
-- HR Manager permissions
(3, 1, 1), (3, 2, 1), (3, 8, 1),
-- Financial Analyst permissions
(4, 4, 1), (4, 5, 1), (4, 8, 1),
-- Security Officer permissions
(5, 1, 1), (5, 7, 1), (5, 6, 1), (5, 8, 1),
-- Employee basic permissions
(6, 1, 1);

-- Assign users to departments
INSERT INTO UserDepartments (user_id, department_id) VALUES
(1, 1), -- Admin in IT
(2, 1), -- John Smith in IT
(3, 2), -- Mary Johnson in HR
(4, 3), -- Robert Brown in Finance
(5, 4); -- Sarah Kumar in Security

-- Insert sample resource permissions
INSERT INTO ResourcePermissions (resource_id, permission_id, required) VALUES
(1, 1, TRUE), (1, 2, TRUE), (1, 3, TRUE), -- User Database requires read, write, delete
(2, 4, TRUE), (2, 5, TRUE), -- Financial System requires financial permissions
(3, 1, TRUE), (3, 2, TRUE), -- HR Portal requires user read/write
(4, 6, TRUE), (4, 7, TRUE), -- Security Dashboard requires admin and audit access
(5, 1, TRUE), (5, 2, TRUE), -- Employee Files requires user permissions
(6, 7, TRUE); -- Audit API requires audit read permission

-- Insert sample access requests
INSERT INTO AccessRequests (user_id, resource_id, permission_id, request_reason, status, reviewed_by, expiry_date) VALUES
(2, 2, 4, 'Need financial data access for dashboard development', 'approved', 1, '2025-12-31'),
(3, 1, 3, 'Need user deletion rights for HR operations', 'pending', NULL, '2025-10-31'),
(4, 6, 7, 'Need audit trail access for compliance reporting', 'approved', 1, '2025-11-30');

-- Insert sample access logs
INSERT INTO AccessLogs (user_id, resource_id, permission_id, access_type, ip_address, user_agent, details) VALUES
(1, 1, 6, 'granted', '192.168.1.100', 'Mozilla/5.0 Admin Browser', 'Admin accessed user database'),
(2, 2, 4, 'granted', '192.168.1.101', 'Mozilla/5.0 Dev Browser', 'Developer accessed financial system'),
(3, 3, 1, 'granted', '192.168.1.102', 'Mozilla/5.0 HR Browser', 'HR manager accessed HR portal'),
(4, 2, 5, 'denied', '192.168.1.103', 'Mozilla/5.0 Finance Browser', 'Financial analyst denied write access to financial system'),
(5, 4, 6, 'granted', '192.168.1.104', 'Mozilla/5.0 Security Browser', 'Security officer accessed security dashboard');

-- Insert sample sessions
INSERT INTO Sessions (session_id, user_id, ip_address, user_agent, status) VALUES
('sess_1234567890abcdef', 1, '192.168.1.100', 'Mozilla/5.0 Admin Browser', 'active'),
('sess_2345678901bcdefg', 2, '192.168.1.101', 'Mozilla/5.0 Dev Browser', 'active'),
('sess_3456789012cdefgh', 3, '192.168.1.102', 'Mozilla/5.0 HR Browser', 'expired'),
('sess_4567890123defghi', 4, '192.168.1.103', 'Mozilla/5.0 Finance Browser', 'active'),
('sess_5678901234efghij', 5, '192.168.1.104', 'Mozilla/5.0 Security Browser', 'terminated');

-- =====================================================
-- 7. BASIC VIEWS FOR REPORTING
-- =====================================================

-- View: User details with roles and departments
CREATE VIEW vw_UserDetails AS
SELECT 
    u.user_id,
    u.username,
    CONCAT(u.first_name, ' ', u.last_name) as full_name,
    u.email,
    u.status,
    GROUP_CONCAT(DISTINCT d.department_name SEPARATOR ', ') as departments,
    GROUP_CONCAT(DISTINCT r.role_name SEPARATOR ', ') as roles
FROM Users u
LEFT JOIN UserDepartments ud ON u.user_id = ud.user_id
LEFT JOIN Departments d ON ud.department_id = d.department_id
LEFT JOIN UserRoles ur ON u.user_id = ur.user_id
LEFT JOIN Roles r ON ur.role_id = r.role_id
GROUP BY u.user_id;

-- View: User permissions
CREATE VIEW vw_UserPermissions AS
SELECT DISTINCT
    u.username,
    p.permission_name,
    r.role_name
FROM Users u
JOIN UserRoles ur ON u.user_id = ur.user_id
JOIN RolePermissions rp ON ur.role_id = rp.role_id
JOIN Permissions p ON rp.permission_id = p.permission_id
JOIN Roles r ON ur.role_id = r.role_id
WHERE u.status = 'active';

-- View: Access audit trail
CREATE VIEW vw_AccessAudit AS
SELECT 
    u.username,
    res.resource_name,
    p.permission_name,
    al.access_type,
    al.access_timestamp
FROM AccessLogs al
LEFT JOIN Users u ON al.user_id = u.user_id
LEFT JOIN Resources res ON al.resource_id = res.resource_id
LEFT JOIN Permissions p ON al.permission_id = p.permission_id
ORDER BY al.access_timestamp DESC;

-- =====================================================
-- 8. EXAMPLE QUERIES (COMMENTED FOR REFERENCE)
-- =====================================================

/*
-- Query 1: Get all users with their roles
SELECT * FROM vw_UserDetails;

-- Query 2: Check user permissions
SELECT * FROM vw_UserPermissions WHERE username = 'jsmith';

-- Query 3: Recent access attempts
SELECT * FROM vw_AccessAudit WHERE access_timestamp >= DATE_SUB(NOW(), INTERVAL 7 DAY);

-- Query 4: Department managers
SELECT 
    d.department_name,
    CONCAT(u.first_name, ' ', u.last_name) as manager_name
FROM Departments d
LEFT JOIN Users u ON d.manager_id = u.user_id;

-- Query 5: Users by role
SELECT 
    r.role_name,
    COUNT(ur.user_id) as user_count
FROM Roles r
LEFT JOIN UserRoles ur ON r.role_id = ur.role_id
GROUP BY r.role_id;
*/

-- =====================================================
-- END OF COMPLETE DATABASE MANAGEMENT SYSTEM
-- =====================================================