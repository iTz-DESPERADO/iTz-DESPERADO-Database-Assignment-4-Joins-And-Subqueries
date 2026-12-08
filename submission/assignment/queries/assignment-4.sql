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