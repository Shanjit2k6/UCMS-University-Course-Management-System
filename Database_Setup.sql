-- UCMS Database Setup Script
-- This script creates the missing tables for the Admin module implementation.

-- 1. Departments
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Departments')
BEGIN
    CREATE TABLE Departments (
        department_id INT PRIMARY KEY IDENTITY(1,1),
        department_name NVARCHAR(100) NOT NULL,
        description NVARCHAR(MAX),
        created_at DATETIME DEFAULT GETDATE()
    );
END

-- 2. Programs
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Programs')
BEGIN
    CREATE TABLE Programs (
        program_id INT PRIMARY KEY IDENTITY(1,1),
        department_id INT FOREIGN KEY REFERENCES Departments(department_id),
        program_name NVARCHAR(100) NOT NULL,
        program_code NVARCHAR(50) UNIQUE NOT NULL,
        duration_years INT,
        created_at DATETIME DEFAULT GETDATE()
    );
END

-- 3. Batches
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Batches')
BEGIN
    CREATE TABLE Batches (
        batch_id INT PRIMARY KEY IDENTITY(1,1),
        program_id INT FOREIGN KEY REFERENCES Programs(program_id),
        batch_name NVARCHAR(100) NOT NULL,
        start_year INT NOT NULL,
        semester_type NVARCHAR(50), -- e.g., Fall, Spring
        current_semester INT DEFAULT 1,
        created_at DATETIME DEFAULT GETDATE()
    );
END

-- 4. Course Types
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'CourseTypes')
BEGIN
    CREATE TABLE CourseTypes (
        type_id INT PRIMARY KEY IDENTITY(1,1),
        type_name NVARCHAR(50) NOT NULL -- Core, Elective, Major, General
    );
    INSERT INTO CourseTypes (type_name) VALUES ('Core'), ('Elective'), ('General'), ('Major');
END

-- 5. Courses
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Courses')
BEGIN
    CREATE TABLE Courses (
        course_id INT PRIMARY KEY IDENTITY(1,1),
        course_code NVARCHAR(20) UNIQUE NOT NULL,
        course_title NVARCHAR(200) NOT NULL,
        credits INT NOT NULL,
        department_id INT FOREIGN KEY REFERENCES Departments(department_id),
        type_id INT FOREIGN KEY REFERENCES CourseTypes(type_id),
        created_at DATETIME DEFAULT GETDATE()
    );
END

-- 6. Course Offerings (Assigning Batch, Lecturer, Period)
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'CourseOfferings')
BEGIN
    CREATE TABLE CourseOfferings (
        offering_id INT PRIMARY KEY IDENTITY(1,1),
        course_id INT FOREIGN KEY REFERENCES Courses(course_id),
        lecturer_id INT, -- To be updated with proper FK to Lecturers
        batch_id INT FOREIGN KEY REFERENCES Batches(batch_id),
        academic_period NVARCHAR(50) NOT NULL, -- e.g., "2024 Semester 1"
        enrollment_limit INT DEFAULT 50,
        status NVARCHAR(20) DEFAULT 'Open', -- Open, Closed, Completed
        created_at DATETIME DEFAULT GETDATE()
    );
END

-- 7. Enrollments
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Enrollments')
BEGIN
    CREATE TABLE Enrollments (
        enrollment_id INT PRIMARY KEY IDENTITY(1,1),
        student_id INT, -- To be updated with proper FK to Students
        offering_id INT FOREIGN KEY REFERENCES CourseOfferings(offering_id),
        enrollment_date DATETIME DEFAULT GETDATE(),
        grade NVARCHAR(5),
        status NVARCHAR(20) DEFAULT 'Enrolled' -- Enrolled, Dropped, Completed
    );
END

-- 8. Student Requests
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'StudentRequests')
BEGIN
    CREATE TABLE StudentRequests (
        request_id INT PRIMARY KEY IDENTITY(1,1),
        student_id INT, -- FK to Students
        request_type NVARCHAR(100) NOT NULL,
        description NVARCHAR(MAX),
        status NVARCHAR(20) DEFAULT 'Pending', -- Pending, Approved, Rejected
        admin_comments NVARCHAR(MAX),
        decision_date DATETIME,
        created_at DATETIME DEFAULT GETDATE()
    );
END

-- 9. Messaging System
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Messages')
BEGIN
    CREATE TABLE Messages (
        message_id INT PRIMARY KEY IDENTITY(1,1),
        sender_id INT NOT NULL,
        sender_role NVARCHAR(20) NOT NULL,
        receiver_id INT NOT NULL,
        receiver_role NVARCHAR(20) NOT NULL,
        content NVARCHAR(MAX) NOT NULL,
        is_read BIT DEFAULT 0,
        sent_at DATETIME DEFAULT GETDATE()
    );
END

-- 10. Notifications
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Notifications')
BEGIN
    CREATE TABLE Notifications (
        notification_id INT PRIMARY KEY IDENTITY(1,1),
        user_id INT NOT NULL,
        user_role NVARCHAR(20) NOT NULL,
        message NVARCHAR(MAX) NOT NULL,
        is_read BIT DEFAULT 0,
        created_at DATETIME DEFAULT GETDATE()
    );
END

-- Adding Foreign Keys that might reference existing Student/Lecturer/Admin tables if IDs were available
-- NOTE: Need to ensure the existing table PKs match these types (INT PRIMARY KEY IDENTITY)
-- Existing table update (if needed):
-- ALTER TABLE Students ADD FOREIGN KEY (program_id) REFERENCES Programs(program_id);
-- ALTER TABLE Students ADD FOREIGN KEY (batch_id) REFERENCES Batches(batch_id);
-- ALTER TABLE Lecturers ADD FOREIGN KEY (department_id) REFERENCES Departments(department_id);
