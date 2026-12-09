# 🗄️ SQL Database Engineering

A Microsoft SQL Server (T-SQL) query set run against two related tables: `organizations-100` (company details) and `organization-financials` (revenue and profit).

**File:** [`organizations_master_queries.sql`](organizations_master_queries.sql)

## What the queries cover

| Section | Skills | Example question answered |
|---|---|---|
| 1. Navigation | `USE`, `sys.tables`, `sp_help` | What tables and columns are in the database? |
| 2. Querying and sorting | `SELECT TOP`, `ORDER BY`, `LIKE` with `%` wildcards | Which 10 companies have the most employees? |
| 3. Aggregation | `COUNT`, `AVG`, `MAX`, `GROUP BY`, `HAVING` | Which countries have more than one company, and what's their average size? |
| 4. Joins | `INNER JOIN`, `LEFT JOIN`, table aliases | What is each company's revenue and profit margin, including companies with no financial data? |

## Key concepts

- **`WHERE` vs `HAVING`:** `WHERE` filters rows *before* grouping; `HAVING` filters groups *after* aggregation.
- **`INNER` vs `LEFT JOIN`:** an inner join keeps only matching rows; a left join keeps every row from the left table and fills missing values with `NULL`.
- **Square brackets** (`[organizations-100]`) are needed in T-SQL when a table name contains a hyphen or space.

## How to run

1. Open SQL Server Management Studio (SSMS) or Azure Data Studio.
2. Import the two CSV tables into a database (this script uses `ashdb`).
3. Run each section of the script in order.
