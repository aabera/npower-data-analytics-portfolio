-- =====================================================================
-- 🚀 ADVANCED SQL SERVER (T-SQL) QUERIES
-- =====================================================================
-- Builds on organizations_master_queries.sql, using the same two tables:
--
--   [organizations-100]        Organization_Id, Name, Website, Country, Description,
--                              Founded, Industry, Number_of_employees
--   [organization-financials]  Organization_Id, Annual_Revenue_USD, Profit_Margin_Pct
--
-- Sections
--   1. CASE expressions          9.  Set operations (UNION / INTERSECT / EXCEPT)
--   2. Subqueries                10. PIVOT
--   3. CTEs (incl. recursive)    11. Temp tables & table variables
--   4. Window functions          12. Views
--   5. Top-N per group           13. Stored procedures
--   6. Duplicates                14. Indexes
--   7. NULL handling             15. Transactions & error handling
--   8. String & date functions   16. Data quality checks
-- =====================================================================

USE ashdb;
GO


-- =====================================================================
-- 1. CASE EXPRESSIONS: create categories from numbers
-- =====================================================================

-- Put every company into a size band based on its number of employees
SELECT
    Name,
    Number_of_employees,
    CASE
        WHEN Number_of_employees < 1000  THEN 'Small'    -- under 1,000 staff
        WHEN Number_of_employees < 5000  THEN 'Medium'   -- 1,000 to 4,999
        ELSE                                  'Large'    -- 5,000 or more
    END AS Size_Band
FROM [organizations-100]
ORDER BY Number_of_employees DESC;

-- Count companies per size band (CASE inside GROUP BY)
SELECT
    CASE
        WHEN Number_of_employees < 1000 THEN 'Small'
        WHEN Number_of_employees < 5000 THEN 'Medium'
        ELSE 'Large'
    END       AS Size_Band,
    COUNT(*)  AS Companies
FROM [organizations-100]
GROUP BY
    CASE
        WHEN Number_of_employees < 1000 THEN 'Small'
        WHEN Number_of_employees < 5000 THEN 'Medium'
        ELSE 'Large'
    END;

-- Conditional aggregation: several counts in ONE pass over the table
SELECT
    Country,
    COUNT(*)                                                       AS Total,
    SUM(CASE WHEN Number_of_employees >= 5000 THEN 1 ELSE 0 END)   AS Large_Companies,
    SUM(CASE WHEN Founded < 2000             THEN 1 ELSE 0 END)    AS Founded_Before_2000
FROM [organizations-100]
GROUP BY Country
ORDER BY Total DESC;


-- =====================================================================
-- 2. SUBQUERIES: a query inside a query
-- =====================================================================

-- Scalar subquery: companies larger than the average company
SELECT Name, Number_of_employees
FROM [organizations-100]
WHERE Number_of_employees > (SELECT AVG(Number_of_employees) FROM [organizations-100])
ORDER BY Number_of_employees DESC;

-- IN subquery: companies that have financial data
SELECT Name, Country
FROM [organizations-100]
WHERE Organization_Id IN (SELECT Organization_Id FROM [organization-financials]);

-- NOT EXISTS: companies with NO financial data (often faster and NULL-safe vs NOT IN)
SELECT org.Name, org.Country
FROM [organizations-100] AS org
WHERE NOT EXISTS (
    SELECT 1
    FROM [organization-financials] AS fin
    WHERE fin.Organization_Id = org.Organization_Id
);

-- Correlated subquery: companies bigger than the average of THEIR OWN industry
-- (the inner query re-runs for each outer row, using o.Industry)
SELECT o.Name, o.Industry, o.Number_of_employees
FROM [organizations-100] AS o
WHERE o.Number_of_employees > (
    SELECT AVG(i.Number_of_employees)
    FROM [organizations-100] AS i
    WHERE i.Industry = o.Industry
);


-- =====================================================================
-- 3. COMMON TABLE EXPRESSIONS (CTEs): name a step, then build on it
-- =====================================================================

-- Single CTE: average size per country, then keep the above-average countries
WITH country_stats AS (
    SELECT Country, AVG(Number_of_employees) AS Avg_Employees
    FROM [organizations-100]
    GROUP BY Country
)
SELECT Country, Avg_Employees
FROM country_stats
WHERE Avg_Employees > (SELECT AVG(Avg_Employees) FROM country_stats)
ORDER BY Avg_Employees DESC;

-- Multiple CTEs chained together: join company + financials, then summarise
WITH company_finance AS (                 -- step 1: combine the two tables
    SELECT org.Name, org.Industry, fin.Annual_Revenue_USD, fin.Profit_Margin_Pct
    FROM [organizations-100] AS org
    INNER JOIN [organization-financials] AS fin
        ON org.Organization_Id = fin.Organization_Id
),
industry_summary AS (                     -- step 2: aggregate by industry
    SELECT
        Industry,
        COUNT(*)                AS Companies,
        SUM(Annual_Revenue_USD) AS Total_Revenue,
        AVG(Profit_Margin_Pct)  AS Avg_Margin
    FROM company_finance
    GROUP BY Industry
)
SELECT *                                  -- step 3: final result
FROM industry_summary
ORDER BY Total_Revenue DESC;

-- Recursive CTE: generate the list of decades from 1970 to 2020
-- (handy for showing decades with ZERO companies, which GROUP BY alone would hide)
WITH decades AS (
    SELECT 1970 AS Decade                 -- anchor: the starting row
    UNION ALL
    SELECT Decade + 10 FROM decades       -- recursive step: add 10 each time
    WHERE Decade < 2020                   -- stop condition
)
SELECT
    d.Decade,
    COUNT(o.Organization_Id) AS Companies_Founded   -- COUNT(column) counts 0 for no match
FROM decades AS d
LEFT JOIN [organizations-100] AS o
    ON o.Founded >= d.Decade AND o.Founded < d.Decade + 10
GROUP BY d.Decade
ORDER BY d.Decade;


-- =====================================================================
-- 4. WINDOW FUNCTIONS: calculations across rows WITHOUT collapsing them
-- =====================================================================

-- Ranking: ROW_NUMBER vs RANK vs DENSE_RANK (they differ only when there are ties)
SELECT
    Name,
    Number_of_employees,
    ROW_NUMBER() OVER (ORDER BY Number_of_employees DESC) AS Row_Num,    -- 1,2,3,4 (always unique)
    RANK()       OVER (ORDER BY Number_of_employees DESC) AS Rnk,        -- 1,2,2,4 (gap after tie)
    DENSE_RANK() OVER (ORDER BY Number_of_employees DESC) AS Dense_Rnk,  -- 1,2,2,3 (no gap)
    NTILE(4)     OVER (ORDER BY Number_of_employees DESC) AS Quartile    -- splits rows into 4 groups
FROM [organizations-100];

-- PARTITION BY: rank companies WITHIN each country (restarts at 1 per country)
SELECT
    Country,
    Name,
    Number_of_employees,
    RANK() OVER (PARTITION BY Country ORDER BY Number_of_employees DESC) AS Rank_In_Country
FROM [organizations-100]
ORDER BY Country, Rank_In_Country;

-- Percent of total and difference from the group average, next to each row
SELECT
    Name,
    Industry,
    Number_of_employees,
    CAST(100.0 * Number_of_employees
         / SUM(Number_of_employees) OVER () AS DECIMAL(5,2))            AS Pct_Of_All_Employees,
    Number_of_employees
         - AVG(Number_of_employees) OVER (PARTITION BY Industry)        AS Diff_From_Industry_Avg
FROM [organizations-100];

-- Running total and moving average, ordered by founding year
SELECT
    Founded,
    Name,
    Number_of_employees,
    SUM(Number_of_employees) OVER (ORDER BY Founded, Name
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)  AS Running_Total_Employees,
    AVG(Number_of_employees) OVER (ORDER BY Founded, Name
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)          AS Moving_Avg_3_Companies
FROM [organizations-100]
ORDER BY Founded, Name;

-- LAG / LEAD: compare each row with the previous / next row
SELECT
    Name,
    Founded,
    LAG(Founded)  OVER (ORDER BY Founded) AS Previous_Founded,   -- value from the row before
    LEAD(Founded) OVER (ORDER BY Founded) AS Next_Founded,       -- value from the row after
    Founded - LAG(Founded) OVER (ORDER BY Founded) AS Years_Since_Previous
FROM [organizations-100];

-- FIRST_VALUE: the biggest company in each industry, shown on every row
SELECT
    Industry,
    Name,
    Number_of_employees,
    FIRST_VALUE(Name) OVER (PARTITION BY Industry ORDER BY Number_of_employees DESC) AS Largest_In_Industry
FROM [organizations-100];


-- =====================================================================
-- 5. TOP-N PER GROUP: a classic interview question
-- =====================================================================

-- The 3 largest companies in EACH country
WITH ranked AS (
    SELECT
        Country,
        Name,
        Number_of_employees,
        ROW_NUMBER() OVER (PARTITION BY Country ORDER BY Number_of_employees DESC) AS rn
    FROM [organizations-100]
)
SELECT Country, Name, Number_of_employees
FROM ranked
WHERE rn <= 3                              -- you can't filter a window function in WHERE directly, hence the CTE
ORDER BY Country, rn;

-- The single most profitable company per industry
WITH ranked_profit AS (
    SELECT
        org.Industry,
        org.Name,
        fin.Profit_Margin_Pct,
        RANK() OVER (PARTITION BY org.Industry ORDER BY fin.Profit_Margin_Pct DESC) AS rnk
    FROM [organizations-100] AS org
    INNER JOIN [organization-financials] AS fin
        ON org.Organization_Id = fin.Organization_Id
)
SELECT Industry, Name, Profit_Margin_Pct
FROM ranked_profit
WHERE rnk = 1;                             -- RANK keeps ties; use ROW_NUMBER for exactly one


-- =====================================================================
-- 6. DUPLICATES: find them, then remove all but one
-- =====================================================================

-- Find names that appear more than once
SELECT Name, COUNT(*) AS Times_Seen
FROM [organizations-100]
GROUP BY Name
HAVING COUNT(*) > 1;

-- Show every duplicate row, numbered within its group
WITH dupes AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY Name, Country ORDER BY Organization_Id) AS rn
    FROM [organizations-100]
)
SELECT * FROM dupes WHERE rn > 1;          -- rn > 1 = the extra copies

-- Delete the extra copies, keeping the first (run the SELECT above first!)
-- WITH dupes AS (
--     SELECT ROW_NUMBER() OVER (PARTITION BY Name, Country ORDER BY Organization_Id) AS rn
--     FROM [organizations-100]
-- )
-- DELETE FROM dupes WHERE rn > 1;


-- =====================================================================
-- 7. NULL HANDLING
-- =====================================================================

SELECT
    org.Name,
    fin.Annual_Revenue_USD,
    ISNULL(fin.Annual_Revenue_USD, 0)            AS Revenue_Or_Zero,        -- T-SQL: replace NULL
    COALESCE(fin.Profit_Margin_Pct, 0)           AS Margin_Or_Zero,         -- standard SQL: first non-NULL
    fin.Annual_Revenue_USD
        / NULLIF(org.Number_of_employees, 0)     AS Revenue_Per_Employee,   -- NULLIF avoids divide-by-zero
    CASE WHEN fin.Organization_Id IS NULL
         THEN 'No financial data' ELSE 'OK' END  AS Data_Status
FROM [organizations-100] AS org
LEFT JOIN [organization-financials] AS fin
    ON org.Organization_Id = fin.Organization_Id;

-- Count missing values per column (COUNT(column) skips NULLs)
SELECT
    COUNT(*)                          AS Total_Rows,
    COUNT(*) - COUNT(Website)         AS Missing_Website,
    COUNT(*) - COUNT(Industry)        AS Missing_Industry,
    COUNT(*) - COUNT(Founded)         AS Missing_Founded
FROM [organizations-100];


-- =====================================================================
-- 8. STRING & DATE FUNCTIONS
-- =====================================================================

SELECT
    Name,
    UPPER(Name)                                    AS Name_Upper,
    LEN(Name)                                      AS Name_Length,
    LEFT(Name, 3)                                  AS First_3_Letters,
    TRIM(Name)                                     AS Name_Trimmed,          -- SQL Server 2017+
    REPLACE(Website, 'https://', '')               AS Domain,
    CHARINDEX(' ', Name)                           AS First_Space_Position,
    CASE WHEN CHARINDEX(' ', Name) > 0
         THEN LEFT(Name, CHARINDEX(' ', Name) - 1)
         ELSE Name END                             AS First_Word,
    CONCAT(Name, ' (', Country, ')')               AS Name_With_Country,
    YEAR(GETDATE()) - Founded                      AS Company_Age_Years,     -- age from founding year
    FORMAT(Number_of_employees, 'N0')              AS Employees_Formatted    -- 12345 -> "12,345"
FROM [organizations-100];

-- STRING_AGG: list all companies per country in one comma-separated cell (SQL Server 2017+)
SELECT
    Country,
    STRING_AGG(Name, ', ') WITHIN GROUP (ORDER BY Name) AS Companies
FROM [organizations-100]
GROUP BY Country;


-- =====================================================================
-- 9. SET OPERATIONS: combine results of two queries
-- =====================================================================

-- UNION: large OR old companies (duplicates removed; UNION ALL keeps them and is faster)
SELECT Name FROM [organizations-100] WHERE Number_of_employees >= 5000
UNION
SELECT Name FROM [organizations-100] WHERE Founded < 1990;

-- INTERSECT: companies that are BOTH large AND old
SELECT Name FROM [organizations-100] WHERE Number_of_employees >= 5000
INTERSECT
SELECT Name FROM [organizations-100] WHERE Founded < 1990;

-- EXCEPT: company IDs with no financial record
SELECT Organization_Id FROM [organizations-100]
EXCEPT
SELECT Organization_Id FROM [organization-financials];


-- =====================================================================
-- 10. PIVOT: turn row values into columns
-- =====================================================================

-- Companies per industry, with one column per size band
SELECT Industry, [Small], [Medium], [Large]
FROM (
    SELECT
        Industry,
        Organization_Id,
        CASE
            WHEN Number_of_employees < 1000 THEN 'Small'
            WHEN Number_of_employees < 5000 THEN 'Medium'
            ELSE 'Large'
        END AS Size_Band
    FROM [organizations-100]
) AS source_rows
PIVOT (
    COUNT(Organization_Id)                       -- what to count in each cell
    FOR Size_Band IN ([Small], [Medium], [Large]) -- which values become columns
) AS pivoted
ORDER BY Industry;


-- =====================================================================
-- 11. TEMP TABLES & TABLE VARIABLES: store an intermediate result
-- =====================================================================

-- Temp table (#): lives until the session ends; can be indexed; good for big results
DROP TABLE IF EXISTS #large_companies;
SELECT Organization_Id, Name, Country, Number_of_employees
INTO #large_companies                            -- SELECT INTO creates the table
FROM [organizations-100]
WHERE Number_of_employees >= 5000;

SELECT Country, COUNT(*) AS Large_Companies
FROM #large_companies
GROUP BY Country;

-- Table variable (@): lives only for this batch; good for small lists
DECLARE @target_countries TABLE (Country NVARCHAR(100));
INSERT INTO @target_countries VALUES ('Canada'), ('United States of America');

SELECT org.Name, org.Country
FROM [organizations-100] AS org
INNER JOIN @target_countries AS t ON t.Country = org.Country;
GO


-- =====================================================================
-- 12. VIEWS: save a query as a virtual table
-- =====================================================================

CREATE OR ALTER VIEW vw_company_financials AS    -- SQL Server 2016 SP1+
SELECT
    org.Organization_Id,
    org.Name,
    org.Country,
    org.Industry,
    org.Number_of_employees,
    fin.Annual_Revenue_USD,
    fin.Profit_Margin_Pct,
    fin.Annual_Revenue_USD / NULLIF(org.Number_of_employees, 0) AS Revenue_Per_Employee
FROM [organizations-100] AS org
LEFT JOIN [organization-financials] AS fin
    ON org.Organization_Id = fin.Organization_Id;
GO

-- Use the view like a normal table
SELECT TOP 10 Name, Revenue_Per_Employee
FROM vw_company_financials
ORDER BY Revenue_Per_Employee DESC;
GO


-- =====================================================================
-- 13. STORED PROCEDURES: reusable queries with parameters
-- =====================================================================

CREATE OR ALTER PROCEDURE usp_companies_by_country
    @Country       NVARCHAR(100),                -- required input
    @Min_Employees INT = 0                       -- optional input with a default
AS
BEGIN
    SET NOCOUNT ON;                              -- don't send "n rows affected" messages
    SELECT Name, Industry, Number_of_employees
    FROM [organizations-100]
    WHERE Country = @Country
      AND Number_of_employees >= @Min_Employees
    ORDER BY Number_of_employees DESC;
END;
GO

-- Run it
EXEC usp_companies_by_country @Country = 'Canada';
EXEC usp_companies_by_country @Country = 'Canada', @Min_Employees = 1000;
GO


-- =====================================================================
-- 14. INDEXES: make lookups and joins faster
-- =====================================================================

-- Speeds up WHERE Country = ... and ORDER BY Number_of_employees
CREATE NONCLUSTERED INDEX IX_org_country_employees
    ON [organizations-100] (Country, Number_of_employees);

-- Speeds up joins on Organization_Id
CREATE NONCLUSTERED INDEX IX_fin_org_id
    ON [organization-financials] (Organization_Id);

-- List the indexes on a table
EXEC sp_helpindex 'organizations-100';
GO


-- =====================================================================
-- 15. TRANSACTIONS & ERROR HANDLING: all-or-nothing changes
-- =====================================================================

BEGIN TRY
    BEGIN TRANSACTION;                           -- start: nothing is permanent yet

    -- example change: correct a country name everywhere
    UPDATE [organizations-100]
    SET Country = 'United States of America'
    WHERE Country IN ('USA', 'United States');

    -- a safety check: undo everything if too many rows changed
    IF @@ROWCOUNT > 50
        THROW 50001, 'Too many rows changed - rolling back.', 1;

    COMMIT TRANSACTION;                          -- success: make the change permanent
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;     -- failure: undo everything since BEGIN
    SELECT ERROR_NUMBER() AS Error_Number, ERROR_MESSAGE() AS Error_Message;
END CATCH;
GO


-- =====================================================================
-- 16. DATA QUALITY CHECKS: run before trusting an analysis
-- =====================================================================

SELECT 'Duplicate IDs' AS Check_Name,
       COUNT(*) - COUNT(DISTINCT Organization_Id) AS Problems
FROM [organizations-100]
UNION ALL
SELECT 'Negative or missing employee counts',
       SUM(CASE WHEN Number_of_employees IS NULL OR Number_of_employees < 0 THEN 1 ELSE 0 END)
FROM [organizations-100]
UNION ALL
SELECT 'Founded in the future',
       SUM(CASE WHEN Founded > YEAR(GETDATE()) THEN 1 ELSE 0 END)
FROM [organizations-100]
UNION ALL
SELECT 'Names with leading/trailing spaces',
       SUM(CASE WHEN Name <> TRIM(Name) THEN 1 ELSE 0 END)
FROM [organizations-100]
UNION ALL
SELECT 'Financial rows with no matching company',
       COUNT(*)
FROM [organization-financials] AS fin
WHERE NOT EXISTS (SELECT 1 FROM [organizations-100] AS org
                  WHERE org.Organization_Id = fin.Organization_Id);
