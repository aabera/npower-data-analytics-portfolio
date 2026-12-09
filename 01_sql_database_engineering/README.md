# 🗄️ SQL Database Engineering

Microsoft SQL Server (T-SQL) queries run against two related tables: `organizations-100` (company details) and `organization-financials` (revenue and profit). There are two scripts, from fundamentals to advanced techniques.

| File | Level | What it covers |
|---|---|---|
| [`organizations_master_queries.sql`](organizations_master_queries.sql) | Fundamentals | Navigation, filtering, sorting, aggregation, joins |
| [`advanced_sql_queries.sql`](advanced_sql_queries.sql) | Advanced | CTEs, window functions, top-N per group, PIVOT, views, stored procedures, indexes, transactions |

---

## Part 1: Fundamentals

| Section | Skills | Example question answered |
|---|---|---|
| 1. Navigation | `USE`, `sys.tables`, `sp_help` | What tables and columns are in the database? |
| 2. Querying and sorting | `SELECT TOP`, `ORDER BY`, `LIKE` with `%` wildcards | Which 10 companies have the most employees? |
| 3. Aggregation | `COUNT`, `AVG`, `MAX`, `GROUP BY`, `HAVING` | Which countries have more than one company, and what's their average size? |
| 4. Joins | `INNER JOIN`, `LEFT JOIN`, table aliases | What is each company's revenue and profit margin, including companies with no financial data? |

## Part 2: Advanced

| # | Section | Skills | Example question answered |
|---|---|---|---|
| 1 | CASE expressions | `CASE WHEN`, conditional aggregation | How many small, medium and large companies are there in each country? |
| 2 | Subqueries | Scalar, `IN`, `NOT EXISTS`, correlated | Which companies are bigger than the average in their own industry? |
| 3 | CTEs | `WITH`, chained CTEs, recursive CTE | How many companies were founded in each decade, including decades with none? |
| 4 | Window functions | `ROW_NUMBER`, `RANK`, `DENSE_RANK`, `NTILE`, `LAG`/`LEAD`, `FIRST_VALUE`, running totals, moving averages | How does each company rank within its country, and what share of all employees does it have? |
| 5 | Top-N per group | `ROW_NUMBER() OVER (PARTITION BY ...)` + CTE | What are the 3 largest companies in each country? |
| 6 | Duplicates | `GROUP BY ... HAVING`, `ROW_NUMBER` delete pattern | Which records are duplicated, and how do we keep only one? |
| 7 | NULL handling | `ISNULL`, `COALESCE`, `NULLIF` | What is revenue per employee, without divide-by-zero errors? |
| 8 | String and date functions | `LEN`, `CHARINDEX`, `CONCAT`, `REPLACE`, `STRING_AGG`, `FORMAT`, `YEAR(GETDATE())` | How old is each company, and which companies are in each country (in one cell)? |
| 9 | Set operations | `UNION`, `INTERSECT`, `EXCEPT` | Which companies are both large and old? |
| 10 | PIVOT | `PIVOT ... FOR ... IN` | How many companies of each size band are in each industry, as columns? |
| 11 | Temp tables | `#temp`, `@table` variables, `SELECT INTO` | How do I store an intermediate result and reuse it? |
| 12 | Views | `CREATE OR ALTER VIEW` | How do I save a reusable company + financials table? |
| 13 | Stored procedures | Parameters, defaults, `EXEC` | How do I re-run a filtered report for any country? |
| 14 | Indexes | `CREATE NONCLUSTERED INDEX`, `sp_helpindex` | How do I make filters and joins faster? |
| 15 | Transactions | `BEGIN TRAN`, `COMMIT`, `ROLLBACK`, `TRY...CATCH`, `THROW` | How do I make a change that is all-or-nothing? |
| 16 | Data quality checks | `UNION ALL` check report | Are there duplicate IDs, impossible values or orphan records? |

---

## Key concepts

- **`WHERE` vs `HAVING`:** `WHERE` filters rows *before* grouping; `HAVING` filters groups *after* aggregation.
- **`INNER` vs `LEFT JOIN`:** an inner join keeps only matching rows; a left join keeps every row from the left table and fills missing values with `NULL`.
- **`ROW_NUMBER` vs `RANK` vs `DENSE_RANK`:** with a tie for 2nd place they give `1,2,3,4`, `1,2,2,4` and `1,2,2,3`.
- **`GROUP BY` vs window functions:** `GROUP BY` collapses rows into one per group; a window function (`OVER (...)`) keeps every row and adds the calculation beside it.
- **Why the CTE in top-N:** a window function can't be used in `WHERE`, so you calculate it in a CTE first and filter afterwards.
- **`NOT EXISTS` vs `NOT IN`:** `NOT IN` returns nothing if the subquery contains a `NULL`; `NOT EXISTS` is NULL-safe.
- **Square brackets** (`[organizations-100]`) are needed in T-SQL when a table name contains a hyphen or space.

## How to run

1. Open SQL Server Management Studio (SSMS) or Azure Data Studio.
2. Import the two CSV tables into a database (these scripts use `ashdb`).
3. Run each section in order. `GO` separates batches, which SQL Server needs before `CREATE VIEW` and `CREATE PROCEDURE`.
4. Some features need newer versions: `TRIM` and `STRING_AGG` need SQL Server 2017+, and `CREATE OR ALTER` needs 2016 SP1+.
