-- Task 01

DECLARE @PageNumber INT = 1;
DECLARE @PageSize INT = 6;

SELECT 
    c.Code,
    UPPER(c.Title) AS Title,
    d.[Name] AS DepartmentName,
    c.CreditHours,
    c.Price
FROM academic.Courses c
JOIN academic.Departments d 
    ON d.Id = c.DepartmentId
WHERE c.IsActive = 1   -- هنا المفروض اعرف كمان القسم نفسه اصلا كمان active ولا لا بس مش مطلوب مني صراحه
ORDER BY 
    c.Price DESC,
    c.Code ASC
OFFSET (@PageNumber - 1) * @PageSize ROWS
FETCH NEXT @PageSize ROWS ONLY;

SELECT COUNT(*) AS TotalCourses
FROM academic.Courses c
JOIN academic.Departments d 
    ON d.Id = c.DepartmentId
WHERE c.IsActive = 1; -- هنا المفروض اعرف كمان القسم نفسه اصلا كمان active ولا لا بس مش مطلوب مني صراحه


-- Task 02

SELECT
    d.Code AS DeptCode,
    d.[Name] AS Department,
    c.Code AS CourseCode,
    ISNULL(c.Title, 'No Courses Available') AS Course
FROM academic.Departments d
LEFT JOIN academic.Courses c
    ON d.Id = c.DepartmentId
ORDER BY
    d.[Name] ASC,
    c.Title ASC;


-- Task 03

SELECT 
    s.StudentNumber AS StudentNo,
    CONCAT(u.FirstName, ' ', u.LastName) AS FullName,
    u.Email,
    ISNULL(u.PhoneNumber, 'Not Provided') AS Phone,
    s.AdmissionDate AS Admitted,
    DATEDIFF(DAY, s.AdmissionDate, GETUTCDATE()) 
        AS DaysSinceAdmission,
    s.CurrentGpa AS GPA
FROM [identity].StudentProfiles s
JOIN [identity].Users u 
    ON u.Id = s.UserId
ORDER BY
    s.AdmissionDate DESC,
    s.StudentNumber ASC;

    
-- Task 04

SELECT 
    c.Code,
    c.Title AS Course,
    c.CreditHours,
    c.Price
FROM academic.Courses c
WHERE c.IsActive = 1
AND NOT EXISTS
(
    SELECT 1
    FROM content.CourseModules cm
    WHERE cm.CourseId = c.Id
)
ORDER BY
    c.CreditHours DESC,
    c.Title ASC;


-- Task 05

SELECT
    s.StudentNumber AS StudentNo,
    i.InvoiceNumber AS Invoice,
    i.TotalAmount AS Total,
    i.PaidAmount AS Paid,
    (i.TotalAmount - i.PaidAmount) AS Remaining,
    CONVERT(VARCHAR(16), i.DueAtUtc, 120) AS DueUtc,
    DATEDIFF(DAY, GETUTCDATE(), i.DueAtUtc) AS DaysUntilDue
FROM finance.Invoices i
JOIN [identity].StudentProfiles s
    ON s.Id = i.StudentId
WHERE i.PaidAmount < i.TotalAmount
ORDER BY
    Remaining DESC,
    i.InvoiceNumber ASC;


-- Task 06

SELECT
    i.InvoiceNumber AS Invoice,
    i.TotalAmount AS InvoiceTotal,
    ISNULL(p.Amount, 0.00) AS Payment,
    CONVERT(VARCHAR(16), p.PaidAtUtc, 120) AS PaidAtUtc,
    CASE
        WHEN p.InvoiceId IS NULL
            THEN 'No Qualifying Payment'
        ELSE 'Payment Recorded'
    END AS Status
FROM finance.Invoices i
LEFT JOIN finance.Payments p
    ON i.Id = p.InvoiceId
    AND p.Amount >= 500
ORDER BY
    i.InvoiceNumber ASC,
    p.PaidAtUtc DESC;


-- Task 07

SELECT 
    c.Title AS Course,
    CONCAT(c.Code, '-', s.SectionCode) AS Section,
    t.[Name] AS Term,
    s.Capacity AS Seats,
    DATEDIFF(DAY,t.StartDate,t.EndDate) AS TermLengthDays
FROM delivery.Sections s
JOIN delivery.AcademicTerms t 
    ON t.Id = s.TermId
JOIN academic.Courses c
    ON c.Id = s.CourseId
    AND c.IsActive = 1
ORDER BY
   t.StartDate DESC,
   Section ASC;


-- Task 08

SELECT
    sp.StudentNumber AS StudentNo,
    CONCAT(u.FirstName, ' ', u.LastName) AS FullName,
    sc.SectionCode AS Section,
    CONVERT(VARCHAR(16), r.EnrolledAtUtc, 120) AS EnrolledAtUtc,
    r.FinalScore,
    ISNULL(CAST(r.FinalGrade AS VARCHAR(7)), 'Pending') AS Grade
FROM delivery.Enrollments r
JOIN delivery.Sections sc
    ON sc.Id = r.SectionId
JOIN [identity].StudentProfiles sp
    ON sp.Id = r.StudentId
JOIN [identity].Users u
    ON u.Id = sp.UserId
ORDER BY
    r.FinalScore DESC,
    sp.StudentNumber ASC;


-- Task 09

SELECT 
    c.Title AS Course,
    cm.Title AS Module,
    l.Title AS Lesson,
    ISNULL(l.EstimatedMinutes, 0) AS Minutes,
    CASE
        WHEN cm.Id IS NULL THEN 'Module Missing'
        WHEN l.Id IS NULL THEN 'Lesson Missing'
        WHEN l.IsPublished = 0 THEN 'Draft'
        ELSE 'Ready'
    END AS [Status]
FROM academic.Courses AS c
LEFT JOIN content.CourseModules AS cm
    ON c.Id = cm.CourseId
LEFT JOIN content.Lessons AS l
    ON cm.Id = l.ModuleId
ORDER BY
    c.Title ASC,
    cm.SortOrder ASC,
    l.SortOrder ASC;

-- Task 10

SELECT 
    ns.EmployeeNumber AS EmployeeNo,
    CONCAT(u.FirstName, ' ', u.LastName) AS Instructor,
    ns.AcademicTitle AS Title,
    c.Title AS Course,
    s.SectionCode AS Section,
    DATEDIFF(MONTH, ns.HireDate, GETUTCDATE()) AS MonthsOfService,
    CASE
        WHEN si.IsPrimary = 1 THEN 'Lead Instructor'
        ELSE 'Supporting Instructor'
    END AS Responsibility
FROM [identity].InstructorProfiles ns 
JOIN [identity].Users u 
    ON ns.UserId = u.Id
JOIN delivery.SectionInstructors si 
    ON ns.Id = si.InstructorId 
JOIN delivery.Sections s 
    ON s.Id = si.SectionId
JOIN academic.Courses c 
    ON c.Id = s.CourseId
ORDER BY
    ns.HireDate ASC,
    Instructor ASC;


-- Task 11

SELECT 
    sp.StudentNumber AS StudentNo,
    CONCAT(u.FirstName, ' ', u.LastName) AS [Name],
    c.Code AS Code,
    c.Title AS Course,
    s.SectionCode AS Section,
    c.PassingScore AS PassMark,
    nr.FinalScore AS Score,
    nr.FinalScore - c.PassingScore AS [Difference],
    CASE
        WHEN nr.FinalScore >= c.PassingScore THEN 'Passed'
        WHEN nr.FinalScore < c.PassingScore THEN 'Failed'
        ELSE 'Pending'
    END AS Result
FROM delivery.Enrollments nr
JOIN [identity].StudentProfiles sp
    ON nr.StudentId = sp.Id
JOIN [identity].Users u 
    ON sp.UserId = u.Id
JOIN delivery.Sections s 
    ON s.Id = nr.SectionId
JOIN academic.Courses c 
    ON c.Id = s.CourseId
ORDER BY 
    c.Title ASC,
    Score DESC;


-- Task 12

SELECT
    c.Title AS Course,
    s.SectionCode AS Section,
    s.Capacity,
    COUNT(*) AS SeatsTaken,
    s.Capacity - COUNT(*) AS SeatsLeft,
    CAST(
        COUNT(*) * 100.0 / NULLIF(s.Capacity, 0)
        AS DECIMAL(10, 2)
    ) AS OccupancyPercent
FROM delivery.Sections AS s
JOIN academic.Courses AS c
    ON c.Id = s.CourseId
JOIN delivery.Enrollments AS e
    ON e.SectionId = s.Id
JOIN ref.EnrollmentStatuses AS es
    ON es.Id = e.EnrollmentStatusId
WHERE c.IsActive = 1
    AND es.CountsTowardCapacity = 1
GROUP BY
    s.Id,
    c.Title,
    s.SectionCode,
    s.Capacity
HAVING COUNT(*) >= 20
ORDER BY
    OccupancyPercent DESC,
    Section ASC;

-- Task 13

SELECT
    c.Code AS Code,
    c.Title AS Course,
    COUNT(nr.FinalScore) AS Graded,
    MAX(nr.FinalScore) AS Highest,
    MIN(nr.FinalScore) AS Lowest,
    CAST(AVG(nr.FinalScore) AS DECIMAL(10, 2)) AS Average,
    COUNT(CASE WHEN nr.FinalScore >= c.PassingScore THEN 1 END) AS Passed,
    COUNT(CASE WHEN nr.FinalScore < c.PassingScore THEN 1 END) AS Failed
FROM academic.Courses c
JOIN delivery.Sections s
    ON c.Id = s.CourseId
JOIN delivery.Enrollments nr
    ON s.Id = nr.SectionId
    AND nr.FinalScore IS NOT NULL
WHERE c.IsActive = 1
GROUP BY
    c.Id,
    c.Code,
    c.Title
HAVING COUNT(nr.FinalScore) >= 10
    AND AVG(nr.FinalScore) >= 85
ORDER BY
    Average DESC,
    c.Code ASC;

-- Task 14

SELECT
    YEAR(r.EnrolledAtUtc) AS [Year],
    MONTH(r.EnrolledAtUtc) AS MonthNumber,
    DATENAME(MONTH, r.EnrolledAtUtc) AS [Month],
    COUNT(*) AS Enrollments,
    COUNT(DISTINCT r.StudentId) AS Students,
    COUNT(DISTINCT s.CourseId) AS Courses
FROM delivery.Enrollments r
JOIN delivery.Sections s
    ON s.Id = r.SectionId
WHERE r.EnrolledAtUtc >= DATEFROMPARTS(YEAR(GETUTCDATE()), 1, 1)
  AND r.EnrolledAtUtc < DATEFROMPARTS(YEAR(GETUTCDATE()) + 1, 1, 1)
GROUP BY
    YEAR(r.EnrolledAtUtc),
    MONTH(r.EnrolledAtUtc),
    DATENAME(MONTH, r.EnrolledAtUtc)
HAVING COUNT(*) >= 20
ORDER BY
    [Year] ASC,
    MonthNumber ASC;

-- Task 15

SELECT
    c1.Code,
    c1.Title AS Course,
    c1.Price
FROM academic.Courses c1
WHERE c1.IsActive = 1 
    AND c1.Price > (
        SELECT AVG(Price)
        FROM academic.Courses
        WHERE IsActive = 1
    )
ORDER BY
    c1.Price DESC,
    c1.Code ASC;


-- Task 16

SELECT
    c1.Code,
    c1.Title AS Course,
    c1.CreditHours,
    c1.Price
FROM academic.Courses c1
WHERE c1.IsActive = 1
    AND c1.CreditHours IN (
        SELECT DISTINCT TOP (2) CreditHours
        FROM academic.Courses
        WHERE IsActive = 1
        ORDER BY CreditHours DESC
    )
ORDER BY
    c1.CreditHours DESC,
    c1.Price DESC,
    c1.Code ASC;


-- Task 17

SELECT
    c1.Code,
    c1.Title AS Course,
    c1.CreditHours,
    c1.Price
FROM academic.Courses c1
WHERE c1.IsActive = 1
    AND c1.Price = (
        SELECT MAX(Price)
        FROM academic.Courses
        WHERE IsActive = 1
            AND Price < (
                SELECT MAX(Price)
                FROM academic.Courses
                WHERE IsActive = 1
            )
    )
ORDER BY
    c1.CreditHours DESC,
    c1.Title ASC,
    c1.Code ASC;


-- Task 18

SELECT
    UPPER(d.[Name]) AS Department,
    c.Code,
    c.Title AS Course,
    c.Price
FROM academic.Departments AS d
JOIN academic.Courses AS c
    ON d.Id = c.DepartmentId
WHERE c.IsActive = 1
    AND c.Price = (
        SELECT MAX(c2.Price)
        FROM academic.Courses AS c2
        WHERE c2.IsActive = 1
            AND c2.DepartmentId = d.Id
    )
ORDER BY
    Department ASC,
    Course ASC,
    c.Code ASC;


-- Task 19

SELECT
    d.[Name] AS Department,
    COUNT(*) AS GradedCourses,
    CAST(AVG(CA.CourseAverage) AS DECIMAL(10, 2))
        AS DepartmentAverage
FROM (
    SELECT
        c.DepartmentId,
        c.Id AS CourseId,
        AVG(e.FinalScore) AS CourseAverage
    FROM academic.Courses AS c
    JOIN delivery.Sections AS s
        ON s.CourseId = c.Id
    JOIN delivery.Enrollments AS e
        ON e.SectionId = s.Id
    WHERE e.FinalScore IS NOT NULL
    GROUP BY
        c.DepartmentId,
        c.Id
) AS CA
JOIN academic.Departments AS d
    ON d.Id = CA.DepartmentId
GROUP BY
    d.Id,
    d.[Name]
ORDER BY
    DepartmentAverage DESC,
    Department ASC;


-- Task 20

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

-- Developer A
SELECT DISTINCT
    s.Id,
    s.StudentNumber
FROM [identity].StudentProfiles AS s
INNER JOIN delivery.Enrollments AS e
    ON e.StudentId = s.Id
ORDER BY s.StudentNumber, s.Id;

-- Developer B
SELECT
    s.Id,
    s.StudentNumber
FROM [identity].StudentProfiles AS s
WHERE EXISTS
(
    SELECT 1
    FROM delivery.Enrollments AS e
    WHERE e.StudentId = s.Id
)
ORDER BY s.StudentNumber, s.Id;

SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;
