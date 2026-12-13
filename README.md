# Banking Data Analysis (SQL)

SQL queries that answer 50 business questions about bank customers, balances, loans, credit risk and branch performance.

## Dataset

One customer-level table, `realistic_banking_dataset`. The data file is not included in this repository.

| Column | Description |
| --- | --- |
| `customer_id` | Customer identifier |
| `customer_name` | Customer name |
| `age`, `gender` | Customer details |
| `branch` | Bank branch |
| `account_type` | Account type, such as Savings or Current |
| `balance` | Account balance |
| `loan_amount` | Loan amount (0 means no loan) |
| `credit_score` | Credit score |
| `transaction_count` | Total number of transactions |
| `account_open_date` | Date the account was opened |

## Business areas covered

- **Customer segmentation:** high, medium and low value customers, premium eligibility
- **Balance concentration:** Pareto analysis, percentiles, outliers
- **Credit and loan risk:** risk profiles, loan-to-balance ratio, default flags
- **Branch performance:** deposits vs loans, rankings, composite score
- **Growth:** monthly acquisition trend, yearly cohorts
- **Data quality:** duplicates, missing and invalid values

## SQL concepts used

- `GROUP BY`, `HAVING` and conditional aggregation with `CASE`
- Subqueries, including correlated subqueries
- Common table expressions (CTEs)
- Window functions: `ROW_NUMBER`, `DENSE_RANK`, `NTILE`, `CUME_DIST`, `LAG`
- Running totals and rolling averages
- Date functions and NULL-safe division with `NULLIF`

## How to run

1. Use MySQL 8.0 or later.
2. Create a database and import your data into a table named `realistic_banking_dataset` with the columns above.
3. Open `banking_data_analysis.sql` and run the queries one at a time.

## Assumptions and limitations

- "Inactive" means fewer than 10 transactions; "active" means 10 or more.
- The composite branch score weights balance 70% and transactions 30%, each scaled against the best branch.
- The customer lifetime value and default risk scores are simple illustrative proxies, not validated models.
- Question 38 (transaction spikes) is not answered because the data has no transaction dates.
