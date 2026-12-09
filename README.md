# NPower Canada: AI & Data Analytics Portfolio

Hands-on work from the **NPower Canada AI and Data Analytics (AIDA) program**: SQL database queries, a machine learning model in Python, and advanced Excel analytics.

![SQL](https://img.shields.io/badge/SQL_Server-T--SQL-CC2927?logo=microsoftsqlserver&logoColor=white)
![Python](https://img.shields.io/badge/Python-pandas_%7C_scikit--learn-3776AB?logo=python&logoColor=white)
![Excel](https://img.shields.io/badge/Excel-Advanced_formulas-217346?logo=microsoftexcel&logoColor=white)

---

## Projects

| # | Project | What it shows | Tools |
|---|---|---|---|
| 01 | [**SQL database engineering**](01_sql_database_engineering) | **Fundamentals:** filtering, sorting, aggregations and joins. **Advanced:** CTEs (including recursive), window functions, top-N per group, PIVOT, views, stored procedures, indexes and transactions | Microsoft SQL Server (T-SQL) |
| 02 | [**Predicting hospital readmission**](02_python_machine_learning) | A decision tree that predicts whether a diabetic patient will be readmitted, with feature engineering, class balancing and full evaluation | Python, pandas, scikit-learn |
| 03 | [**Advanced Excel analytics**](03_advanced_excel_analytics) | Two-way `INDEX`/`MATCH` lookups, error handling with `IFERROR` + `XLOOKUP`, and multi-condition `AND` / `OR` flags | Microsoft Excel |

---

## Highlights

- **Advanced SQL:** window functions (`RANK`, `LAG`/`LEAD`, running totals), top-N per group, recursive CTEs, PIVOT, and reusable views and stored procedures.
- **Feature engineering:** turned text age ranges such as `[40-50)` into numbers (`45`) that a model can use.
- **Imbalanced data:** used `class_weight="balanced"` so the model doesn't just predict the majority class.
- **Honest evaluation:** reports accuracy, a confusion matrix, precision, recall, F1 and feature importances, not accuracy alone.
- **Reference guide:** a write-up of [feature selection criteria and methods](02_python_machine_learning/feature_selection_guide.md) (filter, wrapper and embedded).

---

## Repository structure

```
npower-data-analytics-portfolio/
├── 01_sql_database_engineering/
│   ├── README.md
│   ├── organizations_master_queries.sql
│   └── advanced_sql_queries.sql
├── 02_python_machine_learning/
│   ├── README.md
│   ├── diabetes_readmission_tree.py
│   └── feature_selection_guide.md
└── 03_advanced_excel_analytics/
    └── README.md
```

---

## About me

**Ashenafi Abera**, Data Analyst in Edmonton, Alberta. I'm moving from many years in IT support and database administration into data analytics.

See also my [IBM Data Analyst capstone project](https://github.com/aabera/ibm-data-analyst-capstone) and my [GitHub profile](https://github.com/aabera).
