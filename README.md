# Access Control Management System

A comprehensive database management system designed for enterprise-level access control and security management.

## 📋 Project Overview

This project implements a complete relational database system for managing user access, permissions, and security auditing in an organizational environment. The system provides robust access control mechanisms, user management, and comprehensive audit trails.

**Author:** Ishengoma Kakwezi  
**Date:** September 22, 2025  
**Assignment:** Complete Database Management System

## 🎯 Use Case

The Access Control Management System is designed for organizations that need to:

- Manage employee access to various system resources
- Control permissions based on roles and departments
- Track and audit all access attempts
- Maintain security compliance
- Monitor user sessions and activities

## 🏗️ Database Architecture

### Core Tables

#### **Users Table**

- Stores user account information
- Includes authentication details and user status
- Supports user profile management

#### **Departments Table**

- Organizational structure management
- Department hierarchy with managers
- Links users to organizational units

#### **Roles Table**

- Define job roles and responsibilities
- Role-based access control (RBAC)
- Department-specific roles

#### **Resources Table**

- System resources requiring access control
- Multiple resource types (files, databases, applications, APIs)
- Resource ownership tracking

#### **Permissions Table**

- Granular permission definitions
- Different permission types (read, write, execute, delete, admin)
- Flexible permission assignment

#### **UserProfiles Table**

- Extended user information (One-to-One with Users)
- Personal details and emergency contacts
- Profile management

### Relationship Tables (Many-to-Many)

- **UserRoles** - Users can have multiple roles
- **RolePermissions** - Roles can have multiple permissions
- **ResourcePermissions** - Resources require specific permissions
- **UserDepartments** - Users can belong to multiple departments

### Audit & Control Tables

- **AccessRequests** - Permission request workflow
- **AccessLogs** - Comprehensive audit trail
- **Sessions** - User session management

## 🔗 Relationships Implemented

### One-to-One (1:1)

- Users ↔ UserProfiles

### One-to-Many (1:M)

- Departments → Users (managers)
- Users → Resources (owners)
- Users → AccessRequests (reviewers)

### Many-to-Many (M:M)

- Users ↔ Roles
- Roles ↔ Permissions
- Resources ↔ Permissions
- Users ↔ Departments

## 🛠️ Key Features

### ✅ **Complete Database Schema**

- 11 well-structured tables
- Proper constraints (PRIMARY KEY, FOREIGN KEY, NOT NULL, UNIQUE)
- All relationship types implemented
- Performance indexes

### ✅ **Sample Data**

- 5 sample users across different roles
- 4 departments (IT, HR, Finance, Security)
- 6 roles with appropriate permissions
- 8 different permission types
- 6 system resources with access controls

### ✅ **Reporting Views**

- **vw_UserDetails** - Complete user information with roles and departments
- **vw_UserPermissions** - User permission summary
- **vw_AccessAudit** - Access attempt audit trail

### ✅ **Security Features**

- Comprehensive audit logging
- Session management
- Access request workflow
- Permission-based resource access

## 💾 Installation & Setup

### Prerequisites

- MySQL 5.7 or higher
- Database client (MySQL Workbench, phpMyAdmin, or command line)

### Installation Steps

1. **Clone or Download**

   ```bash
   # Download the Access_management.sql file
   ```

2. **Create Database**

   ```sql
   # The script will automatically create the AccessControlDB database
   mysql -u username -p < Access_management.sql
   ```

3. **Verify Installation**
   ```sql
   USE AccessControlDB;
   SHOW TABLES;
   ```

## 📊 Usage Examples

### View All Users with Their Roles

```sql
SELECT * FROM vw_UserDetails;
```

### Check User Permissions

```sql
SELECT * FROM vw_UserPermissions WHERE username = 'jsmith';
```

### View Recent Access Attempts

```sql
SELECT * FROM vw_AccessAudit
WHERE access_timestamp >= DATE_SUB(NOW(), INTERVAL 7 DAY);
```

### Department Managers

```sql
SELECT
    d.department_name,
    CONCAT(u.first_name, ' ', u.last_name) as manager_name
FROM Departments d
LEFT JOIN Users u ON d.manager_id = u.user_id;
```

### Users by Role

```sql
SELECT
    r.role_name,
    COUNT(ur.user_id) as user_count
FROM Roles r
LEFT JOIN UserRoles ur ON r.role_id = ur.role_id
GROUP BY r.role_id;
```

## 👥 Sample Data Overview

### Users

- **admin** - System Administrator (IT Department)
- **jsmith** - Developer (IT Department)
- **mjohnson** - HR Manager (HR Department)
- **rbrown** - Financial Analyst (Finance Department)
- **skumar** - Security Officer (Security Department)

### Departments

- Information Technology
- Human Resources
- Finance
- Security

### Resources

- User Database
- Financial System
- HR Portal
- Security Dashboard
- Employee Files
- Audit API

## 🔍 Database Design Principles

### Normalization

- Tables are normalized to 3NF
- Eliminates data redundancy
- Ensures data integrity

### Constraints

- Primary keys on all tables
- Foreign key relationships with proper cascading
- NOT NULL constraints on required fields
- UNIQUE constraints on usernames and emails

### Performance

- Strategic indexes on frequently queried columns
- Optimized view definitions
- Efficient relationship structures

## 🔒 Security Considerations

### Access Control

- Role-based permission system
- Resource-level access control
- User status management (active/inactive/suspended)

### Audit Trail

- Complete logging of all access attempts
- Session tracking
- Permission change history

### Data Integrity

- Referential integrity through foreign keys
- Consistent data types and constraints
- Controlled user status transitions

## 📈 Scalability Features

### Modular Design

- Easy to add new resource types
- Flexible permission system
- Extensible role hierarchy

### Performance Optimization

- Indexed frequently queried columns
- Efficient view definitions
- Optimized relationship queries

## 🚀 Future Enhancements

Potential improvements for production deployment:

1. **Password Policies** - Implement password complexity rules
2. **Two-Factor Authentication** - Add 2FA support
3. **Permission Inheritance** - Hierarchical permission structures
4. **API Integration** - REST API for external system integration
5. **Advanced Reporting** - Detailed analytics and dashboards
6. **Notification System** - Alerts for security events

## 📝 Assignment Compliance

This database system fully meets the assignment requirements:

✅ **CREATE DATABASE statement**  
✅ **Well-structured tables**  
✅ **Proper constraints** (PRIMARY KEY, FOREIGN KEY, NOT NULL, UNIQUE)  
✅ **All relationship types** (One-to-One, One-to-Many, Many-to-Many)  
✅ **Real-world use case** (Access Control Management)  
✅ **Complete implementation** in single .sql file

## 📞 Contact

**Author:** Ishengoma Kakwezi  
**Institution:** PLP Academy  
**Course:** Database Management Systems

---

_This project demonstrates comprehensive understanding of relational database design, normalization principles, and real-world application development._
