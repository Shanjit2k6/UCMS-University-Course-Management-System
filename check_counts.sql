SELECT 'CourseOfferings' as TableName, COUNT(*) as Count FROM CourseOfferings
UNION ALL
SELECT 'Course_Offerings' as TableName, COUNT(*) as Count FROM Course_Offerings
