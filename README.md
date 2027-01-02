# SQL Projects

MySQL queries that build sales reports from raw transaction and target data, and check the data before the reports are used.

## Projects

| File | What it does |
|---|---|
| `Monthly_sales_performance_report.sql` | Monthly report for 2026 (January to November): sales, target, achievement, variance, orders, customers, profit margin, average sales per order, running year-to-date sales, and month-on-month growth, with a total row. |
| `Yearly_sales_report.sql` | Year-by-year report from 2022 to 2026: sales, target, achievement, profit margin, running total, and year-over-year growth, with a total row. |
| `Data_validation_checks.sql` | Seven checks on the sales data: duplicate orders, missing values, dates that will not convert, zero or negative amounts, region name consistency, yearly reconciliation, and a scan for error values. |

## Techniques used

- Joins between sales and target tables
- `GROUP BY` aggregation and `COUNT(DISTINCT)`
- Window functions: `SUM() OVER` for running totals and `LAG()` for growth
- Common table expressions (CTEs) and `UNION ALL` for the total row
- `STR_TO_DATE` and `DATE_FORMAT` for date handling
- `NULLIF` to avoid division by zero
- `REGEXP` for scanning error values

## How to run

1. Create a database and import two tables: `sales_data` and `sales_targets`.
2. Run the queries in MySQL 8.0 or later, since the window functions need it.
3. Check that the row counts in `Data_validation_checks.sql` match your source files before running the reports.

## Data

Sample data created for this portfolio. No real customer or company data is included. Dates use the `dd-mm-yyyy` format in the source file.

## Notes

- The monthly report covers 2026 only, and the yearly target also runs to November, so the 2026 achievement figure is like for like.
- Year-over-year growth for 2026 compares January to November 2026 with the full year 2025, so treat that figure as partial.
