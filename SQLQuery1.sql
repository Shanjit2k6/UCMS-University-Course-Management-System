CREATE DATABASE UCMS_DB;
GO

USE UCMS_DB;
GO

/* =========================================================
   1. MASTER TABLES
   ========================================================= */

CREATE TABLE Departments (
    department_id INT IDENTITY(1,1) PRIMARY KEY,
    department_name VARCHAR(150) NOT NULL,
    description TEXT NULL
);
GO

select * from Departments

CREATE TABLE Programs (
    program_id INT IDENTITY(1,1) PRIMARY KEY,
    department_id INT NOT NULL,
    program_name VARCHAR(150) NOT NULL,
    program_code VARCHAR(50) NOT NULL,
    level VARCHAR(50) NULL,
    duration_years INT NULL,
    CONSTRAINT FK_Programs_Departments
        FOREIGN KEY (department_id) REFERENCES Departments(department_id)
);
GO

Select * from Programs

CREATE TABLE Batches (
    batch_id INT IDENTITY(1,1) PRIMARY KEY,
    program_id INT NOT NULL,
    batch_name VARCHAR(100) NOT NULL,
    intake_year INT NULL,
    intake_semester VARCHAR(50) NULL,
    status VARCHAR(50) NULL,
    CONSTRAINT FK_Batches_Programs
        FOREIGN KEY (program_id) REFERENCES Programs(program_id)
);
GO

Select * from Batches

CREATE TABLE Course_Types (
    course_type_id INT IDENTITY(1,1) PRIMARY KEY,
    type_name VARCHAR(100) NOT NULL,
    description TEXT NULL
);
GO

Select * from Course_Types

CREATE TABLE Subjects (
    subject_id INT IDENTITY(1,1) PRIMARY KEY,
    department_id INT NOT NULL,
    subject_name VARCHAR(150) NOT NULL,
    subject_code VARCHAR(50) NOT NULL,
    description TEXT NULL,
    CONSTRAINT FK_Subjects_Departments
        FOREIGN KEY (department_id) REFERENCES Departments(department_id)
);
GO

Select * from Subjects

/* =========================================================
   2. USER TABLES
   ========================================================= */

CREATE TABLE Students (
    student_id INT IDENTITY(1,1) PRIMARY KEY,
    registration_no VARCHAR(50) NOT NULL UNIQUE,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    phone VARCHAR(30) NULL,
    date_of_birth DATE NULL,
    batch_id INT NOT NULL,
    program_id INT NOT NULL,
    status VARCHAR(50) NULL,
    created_at DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_Students_Batches
        FOREIGN KEY (batch_id) REFERENCES Batches(batch_id),
    CONSTRAINT FK_Students_Programs
        FOREIGN KEY (program_id) REFERENCES Programs(program_id)
);
GO

Select * from Students

CREATE TABLE Lecturers (
    lecturer_id INT IDENTITY(1,1) PRIMARY KEY,
    employee_no VARCHAR(50) NOT NULL UNIQUE,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    phone VARCHAR(30) NULL,
    department_id INT NOT NULL,
    specialization VARCHAR(150) NULL,
    status VARCHAR(50) NULL,
    created_at DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_Lecturers_Departments
        FOREIGN KEY (department_id) REFERENCES Departments(department_id)
);
Select * from Lecturers
GO

CREATE TABLE Administrators (
    admin_id INT IDENTITY(1,1) PRIMARY KEY,
    employee_no VARCHAR(50) NOT NULL UNIQUE,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    phone VARCHAR(30) NULL,
    department_id INT NULL,
    status VARCHAR(50) NULL,
    created_at DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_Administrators_Departments
        FOREIGN KEY (department_id) REFERENCES Departments(department_id)
);
 Select * from Administrators



/* =========================================================
   3. COURSE TABLES
   ========================================================= */

CREATE TABLE Courses (
    course_id INT IDENTITY(1,1) PRIMARY KEY,
    department_id INT NOT NULL,
    course_type_id INT NOT NULL,
    course_code VARCHAR(50) NOT NULL UNIQUE,
    course_title VARCHAR(150) NOT NULL,
    credits INT NULL,
    description TEXT NULL,
    level VARCHAR(50) NULL,
    status VARCHAR(50) NULL,
    CONSTRAINT FK_Courses_Departments
        FOREIGN KEY (department_id) REFERENCES Departments(department_id),
    CONSTRAINT FK_Courses_CourseTypes
        FOREIGN KEY (course_type_id) REFERENCES Course_Types(course_type_id)
);
Select * from Courses

CREATE TABLE Course_Subjects (
    course_id INT NOT NULL,
    subject_id INT NOT NULL,
    PRIMARY KEY (course_id, subject_id),
    CONSTRAINT FK_CourseSubjects_Courses
        FOREIGN KEY (course_id) REFERENCES Courses(course_id),
    CONSTRAINT FK_CourseSubjects_Subjects
        FOREIGN KEY (subject_id) REFERENCES Subjects(subject_id)
);
Select * from Course_Subjects

CREATE TABLE Course_Prerequisites (
    course_id INT NOT NULL,
    prerequisite_course_id INT NOT NULL,
    PRIMARY KEY (course_id, prerequisite_course_id),
    CONSTRAINT FK_CoursePrereq_Course
        FOREIGN KEY (course_id) REFERENCES Courses(course_id),
    CONSTRAINT FK_CoursePrereq_PrerequisiteCourse
        FOREIGN KEY (prerequisite_course_id) REFERENCES Courses(course_id),
    CONSTRAINT CHK_CoursePrereq_NotSame
        CHECK (course_id <> prerequisite_course_id)
);
Select * from Course_Prerequisites

CREATE TABLE Course_Offerings (
    offering_id INT IDENTITY(1,1) PRIMARY KEY,
    course_id INT NOT NULL,
    lecturer_id INT NOT NULL,
    batch_id INT NOT NULL,
    academic_year VARCHAR(20) NOT NULL,
    semester VARCHAR(50) NOT NULL,
    max_students INT NOT NULL,
    enrolled_count INT DEFAULT 0,
    status VARCHAR(50) NULL,
    CONSTRAINT FK_CourseOfferings_Courses
        FOREIGN KEY (course_id) REFERENCES Courses(course_id),
    CONSTRAINT FK_CourseOfferings_Lecturers
        FOREIGN KEY (lecturer_id) REFERENCES Lecturers(lecturer_id),
    CONSTRAINT FK_CourseOfferings_Batches
        FOREIGN KEY (batch_id) REFERENCES Batches(batch_id),
    CONSTRAINT CHK_CourseOfferings_MaxStudents
        CHECK (max_students >= 0),
    CONSTRAINT CHK_CourseOfferings_EnrolledCount
        CHECK (enrolled_count >= 0)
);
Select * from Course_Offerings

/* =========================================================
   4. ENROLLMENT / PRIORITY TABLES
   ========================================================= */

CREATE TABLE Enrollments (
    enrollment_id INT IDENTITY(1,1) PRIMARY KEY,
    student_id INT NOT NULL,
    offering_id INT NOT NULL,
    enrollment_date DATETIME DEFAULT GETDATE(),
    enrollment_status VARCHAR(50) NULL,
    CONSTRAINT FK_Enrollments_Students
        FOREIGN KEY (student_id) REFERENCES Students(student_id),
    CONSTRAINT FK_Enrollments_CourseOfferings
        FOREIGN KEY (offering_id) REFERENCES Course_Offerings(offering_id),
    CONSTRAINT UQ_Enrollments_Student_Offering
        UNIQUE (student_id, offering_id)
);
Select * from Enrollments

CREATE TABLE Priority_Lists (
    priority_list_id INT IDENTITY(1,1) PRIMARY KEY,
    student_id INT NOT NULL,
    created_at DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_PriorityLists_Students
        FOREIGN KEY (student_id) REFERENCES Students(student_id)
);
GO

CREATE TABLE Priority_Items (
    priority_item_id INT IDENTITY(1,1) PRIMARY KEY,
    priority_list_id INT NOT NULL,
    offering_id INT NOT NULL,
    priority_order INT NOT NULL,
    CONSTRAINT FK_PriorityItems_PriorityLists
        FOREIGN KEY (priority_list_id) REFERENCES Priority_Lists(priority_list_id),
    CONSTRAINT FK_PriorityItems_CourseOfferings
        FOREIGN KEY (offering_id) REFERENCES Course_Offerings(offering_id),
    CONSTRAINT UQ_PriorityItems_List_Order
        UNIQUE (priority_list_id, priority_order)
);
Select * from Priority_Lists

CREATE TABLE Priority_Allocations (
    allocation_id INT IDENTITY(1,1) PRIMARY KEY,
    priority_item_id INT NOT NULL,
    allocated_status VARCHAR(50) NULL,
    allocated_at DATETIME NULL,
    CONSTRAINT FK_PriorityAllocations_PriorityItems
        FOREIGN KEY (priority_item_id) REFERENCES Priority_Items(priority_item_id)
);
Select * from Priority_Allocations

/* =========================================================
   5. FILE TABLES
   ========================================================= */

CREATE TABLE Files (
    file_id INT IDENTITY(1,1) PRIMARY KEY,
    file_name VARCHAR(255) NOT NULL,
    file_path VARCHAR(500) NOT NULL,
    file_type VARCHAR(100) NULL,
    file_size INT NULL,
    uploaded_at DATETIME DEFAULT GETDATE()
);
Select * from Files

/* =========================================================
   6. ASSIGNMENT / SUBMISSION / GRADE TABLES
   ========================================================= */

CREATE TABLE Assignments (
    assignment_id INT IDENTITY(1,1) PRIMARY KEY,
    offering_id INT NOT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT NULL,
    open_date DATETIME NULL,
    due_date DATETIME NULL,
    total_marks DECIMAL(5,2) NULL,
    weight_percentage DECIMAL(5,2) NULL,
    created_by_lecturer_id INT NOT NULL,
    status VARCHAR(50) NULL,
    CONSTRAINT FK_Assignments_CourseOfferings
        FOREIGN KEY (offering_id) REFERENCES Course_Offerings(offering_id),
    CONSTRAINT FK_Assignments_Lecturers
        FOREIGN KEY (created_by_lecturer_id) REFERENCES Lecturers(lecturer_id)
);
Select * from Assignments

CREATE TABLE Assignment_Files (
    assignment_id INT NOT NULL,
    file_id INT NOT NULL,
    PRIMARY KEY (assignment_id, file_id),
    CONSTRAINT FK_AssignmentFiles_Assignments
        FOREIGN KEY (assignment_id) REFERENCES Assignments(assignment_id),
    CONSTRAINT FK_AssignmentFiles_Files
        FOREIGN KEY (file_id) REFERENCES Files(file_id)
);
Select * from Assignment_Files

CREATE TABLE Submissions (
    submission_id INT IDENTITY(1,1) PRIMARY KEY,
    assignment_id INT NOT NULL,
    student_id INT NOT NULL,
    submitted_at DATETIME DEFAULT GETDATE(),
    attempt_no INT NOT NULL,
    submission_status VARCHAR(50) NULL,
    remarks TEXT NULL,
    CONSTRAINT FK_Submissions_Assignments
        FOREIGN KEY (assignment_id) REFERENCES Assignments(assignment_id),
    CONSTRAINT FK_Submissions_Students
        FOREIGN KEY (student_id) REFERENCES Students(student_id)
);
Select * from Submissions

CREATE TABLE Submission_Files (
    submission_id INT NOT NULL,
    file_id INT NOT NULL,
    PRIMARY KEY (submission_id, file_id),
    CONSTRAINT FK_SubmissionFiles_Submissions
        FOREIGN KEY (submission_id) REFERENCES Submissions(submission_id),
    CONSTRAINT FK_SubmissionFiles_Files
        FOREIGN KEY (file_id) REFERENCES Files(file_id)
);
Select * from Submission_Files

CREATE TABLE Submission_Grades (
    submission_grade_id INT IDENTITY(1,1) PRIMARY KEY,
    submission_id INT NOT NULL,
    graded_by_lecturer_id INT NOT NULL,
    marks_awarded DECIMAL(5,2) NULL,
    feedback TEXT NULL,
    graded_at DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_SubmissionGrades_Submissions
        FOREIGN KEY (submission_id) REFERENCES Submissions(submission_id),
    CONSTRAINT FK_SubmissionGrades_Lecturers
        FOREIGN KEY (graded_by_lecturer_id) REFERENCES Lecturers(lecturer_id)
);
Select * from Submission_Grades

CREATE TABLE Grades (
    grade_id INT IDENTITY(1,1) PRIMARY KEY,
    enrollment_id INT NOT NULL,
    final_marks DECIMAL(5,2) NULL,
    grade_letter VARCHAR(10) NULL,
    gpa_value DECIMAL(3,2) NULL,
    result_status VARCHAR(50) NULL,
    published_at DATETIME NULL,
    CONSTRAINT FK_Grades_Enrollments
        FOREIGN KEY (enrollment_id) REFERENCES Enrollments(enrollment_id),
    CONSTRAINT UQ_Grades_Enrollment UNIQUE (enrollment_id)
);
Select * from Grades

/* =========================================================
   7. SESSION / ATTENDANCE TABLES
   ========================================================= */

CREATE TABLE Sessions (
    session_id INT IDENTITY(1,1) PRIMARY KEY,
    offering_id INT NOT NULL,
    session_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    topic VARCHAR(255) NULL,
    session_type VARCHAR(50) NULL,
    CONSTRAINT FK_Sessions_CourseOfferings
        FOREIGN KEY (offering_id) REFERENCES Course_Offerings(offering_id)
);
Select * from Sessions

CREATE TABLE Attendance (
    attendance_id INT IDENTITY(1,1) PRIMARY KEY,
    session_id INT NOT NULL,
    student_id INT NOT NULL,
    attendance_status VARCHAR(50) NULL,
    marked_at DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_Attendance_Sessions
        FOREIGN KEY (session_id) REFERENCES Sessions(session_id),
    CONSTRAINT FK_Attendance_Students
        FOREIGN KEY (student_id) REFERENCES Students(student_id),
    CONSTRAINT UQ_Attendance_Session_Student
        UNIQUE (session_id, student_id)
);
Select * from Attendance

/* =========================================================
   8. REQUEST / DECISION TABLES
   ========================================================= */

CREATE TABLE Student_Requests (
    request_id INT IDENTITY(1,1) PRIMARY KEY,
    student_id INT NOT NULL,
    request_type VARCHAR(100) NOT NULL,
    description TEXT NULL,
    request_status VARCHAR(50) NULL,
    created_at DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_StudentRequests_Students
        FOREIGN KEY (student_id) REFERENCES Students(student_id)
);
Select * from Student_Requests

CREATE TABLE Decision_Log (
    decision_log_id INT IDENTITY(1,1) PRIMARY KEY,
    request_id INT NOT NULL,
    decided_by_admin_id INT NULL,
    decided_by_lecturer_id INT NULL,
    decision VARCHAR(100) NULL,
    comments TEXT NULL,
    decision_date DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_DecisionLog_StudentRequests
        FOREIGN KEY (request_id) REFERENCES Student_Requests(request_id),
    CONSTRAINT FK_DecisionLog_Administrators
        FOREIGN KEY (decided_by_admin_id) REFERENCES Administrators(admin_id),
    CONSTRAINT FK_DecisionLog_Lecturers
        FOREIGN KEY (decided_by_lecturer_id) REFERENCES Lecturers(lecturer_id)
);
Select * from Decision_Log
/* =========================================================
   9. CONVERSATION / MESSAGE TABLES
   ========================================================= */

CREATE TABLE Conversations (
    conversation_id INT IDENTITY(1,1) PRIMARY KEY,
    created_at DATETIME DEFAULT GETDATE(),
    conversation_type VARCHAR(50) NULL
);
Select * from Conversations

CREATE TABLE Conversation_Students (
    conversation_id INT NOT NULL,
    student_id INT NOT NULL,
    PRIMARY KEY (conversation_id, student_id),
    CONSTRAINT FK_ConversationStudents_Conversations
        FOREIGN KEY (conversation_id) REFERENCES Conversations(conversation_id),
    CONSTRAINT FK_ConversationStudents_Students
        FOREIGN KEY (student_id) REFERENCES Students(student_id)
);
Select * from Conversation_Students

CREATE TABLE Conversation_Lecturers (
    conversation_id INT NOT NULL,
    lecturer_id INT NOT NULL,
    PRIMARY KEY (conversation_id, lecturer_id),
    CONSTRAINT FK_ConversationLecturers_Conversations
        FOREIGN KEY (conversation_id) REFERENCES Conversations(conversation_id),
    CONSTRAINT FK_ConversationLecturers_Lecturers
        FOREIGN KEY (lecturer_id) REFERENCES Lecturers(lecturer_id)
);
Select * from Conversation_Lecturers

CREATE TABLE Conversation_Administrators (
    conversation_id INT NOT NULL,
    admin_id INT NOT NULL,
    PRIMARY KEY (conversation_id, admin_id),
    CONSTRAINT FK_ConversationAdmins_Conversations
        FOREIGN KEY (conversation_id) REFERENCES Conversations(conversation_id),
    CONSTRAINT FK_ConversationAdmins_Administrators
        FOREIGN KEY (admin_id) REFERENCES Administrators(admin_id)
);
Select * from Conversation_Administrators

CREATE TABLE Messages (
    message_id INT IDENTITY(1,1) PRIMARY KEY,
    conversation_id INT NOT NULL,
    sender_student_id INT NULL,
    sender_lecturer_id INT NULL,
    sender_admin_id INT NULL,
    message_text TEXT NOT NULL,
    sent_at DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_Messages_Conversations
        FOREIGN KEY (conversation_id) REFERENCES Conversations(conversation_id),
    CONSTRAINT FK_Messages_Students
        FOREIGN KEY (sender_student_id) REFERENCES Students(student_id),
    CONSTRAINT FK_Messages_Lecturers
        FOREIGN KEY (sender_lecturer_id) REFERENCES Lecturers(lecturer_id),
    CONSTRAINT FK_Messages_Administrators
        FOREIGN KEY (sender_admin_id) REFERENCES Administrators(admin_id),
    CONSTRAINT CHK_Messages_OneSender
        CHECK (
            (CASE WHEN sender_student_id IS NOT NULL THEN 1 ELSE 0 END) +
            (CASE WHEN sender_lecturer_id IS NOT NULL THEN 1 ELSE 0 END) +
            (CASE WHEN sender_admin_id IS NOT NULL THEN 1 ELSE 0 END)
            = 1
        )
);
Select * from Messages

/* =========================================================
   10. NOTIFICATION TABLES
   ========================================================= */

CREATE TABLE Student_Notifications (
    notification_id INT IDENTITY(1,1) PRIMARY KEY,
    student_id INT NOT NULL,
    title VARCHAR(200) NOT NULL,
    message TEXT NULL,
    is_read BIT DEFAULT 0,
    created_at DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_StudentNotifications_Students
        FOREIGN KEY (student_id) REFERENCES Students(student_id)
);
Select * from Student_Notifications

CREATE TABLE Lecturer_Notifications (
    notification_id INT IDENTITY(1,1) PRIMARY KEY,
    lecturer_id INT NOT NULL,
    title VARCHAR(200) NOT NULL,
    message TEXT NULL,
    is_read BIT DEFAULT 0,
    created_at DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_LecturerNotifications_Lecturers
        FOREIGN KEY (lecturer_id) REFERENCES Lecturers(lecturer_id)
);
Select * from Lecturer_Notifications

CREATE TABLE Administrator_Notifications (
    notification_id INT IDENTITY(1,1) PRIMARY KEY,
    admin_id INT NOT NULL,
    title VARCHAR(200) NOT NULL,
    message TEXT NULL,
    is_read BIT DEFAULT 0,
    created_at DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_AdminNotifications_Administrators
        FOREIGN KEY (admin_id) REFERENCES Administrators(admin_id)
);
Select * from Administrator_Notifications

/* =========================================================
   11. USEFUL INDEXES
   ========================================================= */

CREATE INDEX IX_Students_ProgramId ON Students(program_id);
CREATE INDEX IX_Students_BatchId ON Students(batch_id);

CREATE INDEX IX_Lecturers_DepartmentId ON Lecturers(department_id);
CREATE INDEX IX_Administrators_DepartmentId ON Administrators(department_id);

CREATE INDEX IX_Programs_DepartmentId ON Programs(department_id);
CREATE INDEX IX_Batches_ProgramId ON Batches(program_id);

CREATE INDEX IX_Subjects_DepartmentId ON Subjects(department_id);
CREATE INDEX IX_Courses_DepartmentId ON Courses(department_id);
CREATE INDEX IX_Courses_CourseTypeId ON Courses(course_type_id);

CREATE INDEX IX_CourseOfferings_CourseId ON Course_Offerings(course_id);
CREATE INDEX IX_CourseOfferings_LecturerId ON Course_Offerings(lecturer_id);
CREATE INDEX IX_CourseOfferings_BatchId ON Course_Offerings(batch_id);

CREATE INDEX IX_Enrollments_StudentId ON Enrollments(student_id);
CREATE INDEX IX_Enrollments_OfferingId ON Enrollments(offering_id);

CREATE INDEX IX_Assignments_OfferingId ON Assignments(offering_id);
CREATE INDEX IX_Submissions_AssignmentId ON Submissions(assignment_id);
CREATE INDEX IX_Submissions_StudentId ON Submissions(student_id);

CREATE INDEX IX_Sessions_OfferingId ON Sessions(offering_id);
CREATE INDEX IX_Attendance_SessionId ON Attendance(session_id);

CREATE INDEX IX_StudentRequests_StudentId ON Student_Requests(student_id);
CREATE INDEX IX_DecisionLog_RequestId ON Decision_Log(request_id);

CREATE INDEX IX_Messages_ConversationId ON Messages(conversation_id);
GO

