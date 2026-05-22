-- UCMS Database Cleanup Script
-- Purpose: Safely deletes all data from the UCMS_DB to remove dummy data and resets Identity seeds.
-- IMPORTANT: Make sure to back up your database before running this if you have any real data!

BEGIN TRANSACTION;
BEGIN TRY

    -- 1. Disable all foreign key constraints to prevent deletion conflicts
    EXEC sp_MSforeachtable "ALTER TABLE ? NOCHECK CONSTRAINT all";

    -- 2. Delete data from transactional and child tables
    DELETE FROM Notifications;
    DELETE FROM Messages;
    DELETE FROM StudentRequests;
    DELETE FROM Enrollments;
    DELETE FROM CourseOfferings;
    
    -- 3. Delete data from core academic tables
    DELETE FROM Courses;
    DELETE FROM Subjects;
    DELETE FROM CourseTypes;
    DELETE FROM Batches;
    DELETE FROM Programs;
    DELETE FROM Departments;

    -- NOTE: If you also want to wipe out User accounts, uncomment the following:
    -- DELETE FROM Students;
    -- DELETE FROM Lecturers;
    -- DELETE FROM Administrators;

    -- 4. Reset Identity seeds so new records start at ID 1
    DBCC CHECKIDENT ('Notifications', RESEED, 0);
    DBCC CHECKIDENT ('Messages', RESEED, 0);
    DBCC CHECKIDENT ('StudentRequests', RESEED, 0);
    DBCC CHECKIDENT ('Enrollments', RESEED, 0);
    DBCC CHECKIDENT ('CourseOfferings', RESEED, 0);
    DBCC CHECKIDENT ('Courses', RESEED, 0);
    -- Subject table might not exist in original schema, handle carefully
    IF EXISTS (SELECT * FROM sys.tables WHERE name = 'Subjects') DBCC CHECKIDENT ('Subjects', RESEED, 0);
    DBCC CHECKIDENT ('CourseTypes', RESEED, 0);
    DBCC CHECKIDENT ('Batches', RESEED, 0);
    DBCC CHECKIDENT ('Programs', RESEED, 0);
    DBCC CHECKIDENT ('Departments', RESEED, 0);

    -- 5. Re-enable all foreign key constraints
    EXEC sp_MSforeachtable "ALTER TABLE ? WITH CHECK CHECK CONSTRAINT all";

    PRINT 'Cleanup completed successfully! All dummy data removed and identities reset.';
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    ROLLBACK TRANSACTION;
    PRINT 'Error occurred during cleanup: ' + ERROR_MESSAGE();
    -- Attempt to re-enable constraints just in case
    EXEC sp_MSforeachtable "ALTER TABLE ? WITH CHECK CHECK CONSTRAINT all";
END CATCH;
