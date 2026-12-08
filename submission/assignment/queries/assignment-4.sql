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
