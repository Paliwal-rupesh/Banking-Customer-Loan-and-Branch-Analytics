-- Banking Data Analysis (MySQL 8)
-- Table: realistic_banking_dataset

-- 1. Find top 10 customers contributing highest balance in each branch
WITH ranked AS (
    SELECT branch, customer_id, customer_name, balance,
           ROW_NUMBER() OVER (PARTITION BY branch ORDER BY balance DESC) AS rn
    FROM realistic_banking_dataset
)
SELECT * FROM ranked
WHERE rn <= 10
ORDER BY branch, rn;

-- 2. Calculate branch-wise total deposits vs total loans
SELECT branch, SUM(balance) AS total_deposits, SUM(loan_amount) AS total_loans
FROM realistic_banking_dataset
GROUP BY branch;

-- 3. Find % of customers having loans in each branch
SELECT branch,
       COUNT(customer_id) AS total_customers,
       SUM(CASE WHEN loan_amount > 0 THEN 1 ELSE 0 END) AS customers_with_loans,
       ROUND(SUM(CASE WHEN loan_amount > 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(customer_id), 2) AS loan_percentage
FROM realistic_banking_dataset
GROUP BY branch
ORDER BY loan_percentage DESC;

-- 4. Identify customers whose balance is below branch average
SELECT * FROM realistic_banking_dataset r
WHERE balance < (SELECT AVG(balance) FROM realistic_banking_dataset WHERE branch = r.branch);

-- 5. Find average credit score of customers who have loans vs who don't
SELECT CASE WHEN loan_amount > 0 THEN 'Has loan' ELSE 'No loan' END AS loan_status,
       ROUND(AVG(credit_score), 2) AS avg_credit_score
FROM realistic_banking_dataset
GROUP BY loan_status;

-- 6. Find branch with highest number of high-value customers (balance > 2 lakh)
SELECT branch, COUNT(customer_id) AS high_value_customers
FROM realistic_banking_dataset
WHERE balance > 200000
GROUP BY branch
ORDER BY high_value_customers DESC
LIMIT 1;

-- 7. Calculate ratio of loan customers to non-loan customers
SELECT branch,
       ROUND(SUM(CASE WHEN loan_amount > 0 THEN 1 ELSE 0 END) /
             NULLIF(SUM(CASE WHEN loan_amount = 0 THEN 1 ELSE 0 END), 0), 2) AS loan_to_non_loan_ratio
FROM realistic_banking_dataset
GROUP BY branch;

-- 8. Find customers whose transaction count is above overall average
SELECT customer_name, branch, account_type, balance, transaction_count
FROM realistic_banking_dataset
WHERE transaction_count > (SELECT AVG(transaction_count) FROM realistic_banking_dataset);

-- 9. Identify inactive customers (transaction_count < 10)
SELECT customer_name, customer_id, branch, account_type, transaction_count, credit_score
FROM realistic_banking_dataset
WHERE transaction_count < 10;

-- 10. Find branch with highest average transaction activity
SELECT branch
FROM realistic_banking_dataset
GROUP BY branch
HAVING AVG(transaction_count) = (
    SELECT MAX(avg_transaction)
    FROM (SELECT AVG(transaction_count) AS avg_transaction
          FROM realistic_banking_dataset
          GROUP BY branch) sub
);

-- 11. Get distribution of customers across age groups (18-25, 26-40, 41-60, 60+)
SELECT CASE WHEN age BETWEEN 18 AND 25 THEN '18-25'
            WHEN age BETWEEN 26 AND 40 THEN '26-40'
            WHEN age BETWEEN 41 AND 60 THEN '41-60'
            WHEN age > 60 THEN '60+'
       END AS age_category,
       COUNT(*) AS total_customers
FROM realistic_banking_dataset
GROUP BY age_category
ORDER BY age_category;

-- 12. Find customers who have both high balance and high loan
SELECT customer_name, balance, loan_amount
FROM realistic_banking_dataset
WHERE balance > 200000 AND loan_amount > 100000
ORDER BY balance DESC, loan_amount DESC;

-- 13. Identify customers with zero loan but high credit score (>750)
SELECT * FROM realistic_banking_dataset
WHERE credit_score > 750 AND loan_amount = 0;

-- 14. Find % contribution of each branch to total bank balance
SELECT branch,
       ROUND(SUM(balance) * 100.0 / (SELECT SUM(balance) FROM realistic_banking_dataset), 2) AS branch_percentage
FROM realistic_banking_dataset
GROUP BY branch
ORDER BY branch_percentage DESC;

-- 15. Find customers whose credit score is lower than branch average
SELECT * FROM realistic_banking_dataset r
WHERE credit_score < (SELECT AVG(credit_score) FROM realistic_banking_dataset WHERE branch = r.branch);

-- 16. Identify top 5 branches with highest loan disbursement
SELECT branch, SUM(loan_amount) AS total_disbursement
FROM realistic_banking_dataset
GROUP BY branch
ORDER BY total_disbursement DESC
LIMIT 5;

-- 17. Find customers with extreme balances (top 5% and bottom 5%)
WITH customer_groups AS (
    SELECT customer_id, customer_name, balance,
           NTILE(20) OVER (ORDER BY balance) AS grp
    FROM realistic_banking_dataset
)
SELECT * FROM customer_groups
WHERE grp = 1 OR grp = 20;

-- 18. Compare average balance between Savings and Current accounts
SELECT account_type, ROUND(AVG(balance), 2) AS avg_balance
FROM realistic_banking_dataset
WHERE account_type IN ('Savings', 'Current')
GROUP BY account_type;

-- 19. Find branch where average credit score is lowest
SELECT branch, AVG(credit_score) AS avg_credit_score
FROM realistic_banking_dataset
GROUP BY branch
ORDER BY avg_credit_score ASC
LIMIT 1;

-- 20. Identify customers who opened account before 2018 but still active
-- Active means 10 or more transactions (opposite of question 9)
SELECT customer_id, customer_name, branch, account_open_date, transaction_count
FROM realistic_banking_dataset
WHERE account_open_date < '2018-01-01' AND transaction_count >= 10;

-- 21. Find customers with balance > loan amount
SELECT customer_name, branch, balance, loan_amount
FROM realistic_banking_dataset
WHERE balance > loan_amount;

-- 22. Identify customers with loan but very low transaction count
SELECT customer_id, customer_name, loan_amount, transaction_count
FROM realistic_banking_dataset
WHERE loan_amount > 0 AND transaction_count < 10;

-- 23. Find average loan amount per age group
SELECT CASE WHEN age BETWEEN 18 AND 25 THEN '18-25'
            WHEN age BETWEEN 26 AND 40 THEN '26-40'
            WHEN age BETWEEN 41 AND 60 THEN '41-60'
            WHEN age > 60 THEN '60+'
       END AS age_category,
       ROUND(AVG(loan_amount), 2) AS avg_loan_amount
FROM realistic_banking_dataset
GROUP BY age_category
ORDER BY avg_loan_amount DESC;

-- 24. Detect customers with unusually high transactions (> 95th percentile)
WITH txn AS (
    SELECT customer_id, customer_name, transaction_count,
           CUME_DIST() OVER (ORDER BY transaction_count) AS cume
    FROM realistic_banking_dataset
)
SELECT * FROM txn
WHERE cume > 0.95;

-- 25. Find branch-wise median balance
WITH ordered AS (
    SELECT branch, balance,
           ROW_NUMBER() OVER (PARTITION BY branch ORDER BY balance) AS rn,
           COUNT(*) OVER (PARTITION BY branch) AS cnt
    FROM realistic_banking_dataset
)
SELECT branch, AVG(balance) AS median_balance
FROM ordered
WHERE rn IN (FLOOR((cnt + 1) / 2), FLOOR((cnt + 2) / 2))
GROUP BY branch;

-- 26. Perform customer segmentation (High Value / Medium / Low) using CASE
SELECT customer_id, customer_name, balance,
       CASE WHEN balance >= 200000 THEN 'High value'
            WHEN balance >= 100000 THEN 'Medium value'
            ELSE 'Low value'
       END AS customer_segment
FROM realistic_banking_dataset;

-- 27. Create risk profile based on credit_score + loan_amount
SELECT customer_id, customer_name, loan_amount, credit_score,
       CASE WHEN credit_score <= 600 AND loan_amount >= 300000 THEN 'High risk'
            WHEN credit_score <= 750 AND loan_amount >= 150000 THEN 'Medium risk'
            ELSE 'Low risk'
       END AS risk_profile
FROM realistic_banking_dataset;

-- 28. Rank customers within branch by balance and loan separately
SELECT customer_id, customer_name, branch, balance, loan_amount,
       DENSE_RANK() OVER (PARTITION BY branch ORDER BY balance DESC) AS balance_rank,
       DENSE_RANK() OVER (PARTITION BY branch ORDER BY loan_amount DESC) AS loan_rank
FROM realistic_banking_dataset;

-- 29. Identify top customers contributing 80% of total balance (Pareto)
WITH customer_balance AS (
    SELECT customer_id, customer_name, SUM(balance) AS total_balance
    FROM realistic_banking_dataset
    GROUP BY customer_id, customer_name
),
pareto AS (
    SELECT customer_id, customer_name, total_balance,
           SUM(total_balance) OVER (ORDER BY total_balance DESC) AS running_balance,
           SUM(total_balance) OVER () AS overall_balance
    FROM customer_balance
)
SELECT customer_id, customer_name, total_balance,
       ROUND(running_balance * 100.0 / overall_balance, 2) AS cumulative_pct
FROM pareto
WHERE running_balance <= overall_balance * 0.80
ORDER BY total_balance DESC;

-- 30. Calculate rolling average of transactions per branch over time
SELECT branch, customer_name, account_open_date,
       AVG(transaction_count) OVER (
           PARTITION BY branch
           ORDER BY account_open_date
           ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
       ) AS rolling_avg_transactions
FROM realistic_banking_dataset;

-- 31. Detect duplicate customers based on name + branch + age
SELECT customer_name, branch, age, COUNT(*) AS duplicate_count
FROM realistic_banking_dataset
GROUP BY customer_name, branch, age
HAVING COUNT(*) > 1;

-- 32. Identify churn risk customers (low transactions + high balance assumption)
WITH customer_metrics AS (
    SELECT customer_id, customer_name,
           AVG(balance) AS avg_balance,
           SUM(transaction_count) AS total_transactions
    FROM realistic_banking_dataset
    GROUP BY customer_id, customer_name
),
thresholds AS (
    SELECT AVG(total_transactions) AS avg_transactions, AVG(avg_balance) AS avg_balance
    FROM customer_metrics
)
SELECT cm.customer_id, cm.customer_name, cm.total_transactions, cm.avg_balance
FROM customer_metrics cm
CROSS JOIN thresholds t
WHERE cm.total_transactions < t.avg_transactions
  AND cm.avg_balance > t.avg_balance
ORDER BY cm.avg_balance DESC;

-- 33. Calculate loan utilization ratio (loan / balance) and rank customers
SELECT customer_id, customer_name, loan_amount, balance,
       ROUND(loan_amount / NULLIF(balance, 0), 2) AS loan_utilization_ratio,
       DENSE_RANK() OVER (ORDER BY loan_amount / NULLIF(balance, 0) DESC) AS customer_rank
FROM realistic_banking_dataset
ORDER BY customer_rank;

-- 34. Find customers whose balance is above branch average
WITH customer_balance AS (
    SELECT customer_id, customer_name, branch, balance,
           AVG(balance) OVER (PARTITION BY branch) AS branch_avg_balance
    FROM realistic_banking_dataset
)
SELECT * FROM customer_balance
WHERE balance > branch_avg_balance;

-- 35. Generate monthly customer acquisition trend
WITH monthly AS (
    SELECT DATE_FORMAT(account_open_date, '%Y-%m') AS acquisition_month,
           COUNT(DISTINCT customer_id) AS new_customers
    FROM realistic_banking_dataset
    GROUP BY acquisition_month
)
SELECT acquisition_month, new_customers,
       LAG(new_customers) OVER (ORDER BY acquisition_month) AS prev_month,
       ROUND((new_customers - LAG(new_customers) OVER (ORDER BY acquisition_month)) * 100.0
             / LAG(new_customers) OVER (ORDER BY acquisition_month), 2) AS growth_pct
FROM monthly;

-- 36. Perform cohort analysis based on account_open_date year
WITH cohort_stats AS (
    SELECT YEAR(account_open_date) AS cohort_year,
           COUNT(DISTINCT customer_id) AS customer_count,
           AVG(balance) AS avg_balance
    FROM realistic_banking_dataset
    GROUP BY cohort_year
)
SELECT cohort_year, customer_count, ROUND(avg_balance, 2) AS avg_balance,
       DENSE_RANK() OVER (ORDER BY avg_balance DESC) AS cohort_rank
FROM cohort_stats;

-- 37. Identify branches with high risk exposure (high loans + low credit score avg)
WITH branch_risk AS (
    SELECT branch, SUM(loan_amount) AS total_loans, AVG(credit_score) AS avg_credit_score
    FROM realistic_banking_dataset
    GROUP BY branch
)
SELECT branch, total_loans, ROUND(avg_credit_score, 2) AS avg_credit_score,
       DENSE_RANK() OVER (ORDER BY total_loans DESC, avg_credit_score ASC) AS risk_rank
FROM branch_risk;

-- 38. Find customers with sudden spike in transactions
-- Not possible with this dataset: it has no transaction dates,
-- only a total transaction_count for each customer.

-- 39. Compare credit score distribution across branches
SELECT branch,
       MIN(credit_score) AS min_score,
       ROUND(AVG(credit_score), 2) AS avg_score,
       MAX(credit_score) AS max_score,
       DENSE_RANK() OVER (ORDER BY AVG(credit_score) DESC) AS branch_rank
FROM realistic_banking_dataset
GROUP BY branch;

-- 40. Identify outliers in balance using Z-score logic
WITH stats AS (
    SELECT AVG(balance) AS avg_balance, STDDEV(balance) AS std_balance
    FROM realistic_banking_dataset
),
scored AS (
    SELECT customer_id, customer_name, balance,
           (balance - avg_balance) / NULLIF(std_balance, 0) AS z_score
    FROM realistic_banking_dataset
    CROSS JOIN stats
)
SELECT customer_id, customer_name, balance, ROUND(z_score, 2) AS z_score,
       CASE WHEN ABS(z_score) > 3 THEN 'Extreme outlier'
            WHEN ABS(z_score) > 2 THEN 'Moderate outlier'
            ELSE 'Normal'
       END AS outlier_type
FROM scored;

-- 41. Find top performing branches based on composite score (balance + transactions)
-- Each measure is scaled against the best branch, then weighted 70/30
WITH performance AS (
    SELECT branch, SUM(balance) AS total_balance, SUM(transaction_count) AS total_transactions
    FROM realistic_banking_dataset
    GROUP BY branch
),
scored AS (
    SELECT branch, total_balance, total_transactions,
           0.7 * total_balance / MAX(total_balance) OVER () +
           0.3 * total_transactions / MAX(total_transactions) OVER () AS composite_score
    FROM performance
)
SELECT branch, total_balance, total_transactions,
       ROUND(composite_score, 3) AS composite_score,
       DENSE_RANK() OVER (ORDER BY composite_score DESC) AS performance_rank
FROM scored;

-- 42. Create customer lifetime value proxy (balance + transactions - loan weight)
SELECT customer_id, customer_name, balance, transaction_count, loan_amount,
       ROUND(balance + transaction_count * 1000 - loan_amount * 0.30, 2) AS clv_proxy,
       DENSE_RANK() OVER (
           ORDER BY balance + transaction_count * 1000 - loan_amount * 0.30 DESC
       ) AS customer_rank
FROM realistic_banking_dataset;

-- 43. Identify customers eligible for premium banking (high balance + high credit score)
WITH customer_scores AS (
    SELECT customer_id, customer_name, balance, credit_score,
           NTILE(5) OVER (ORDER BY balance DESC) AS balance_bucket,
           NTILE(5) OVER (ORDER BY credit_score DESC) AS credit_bucket
    FROM realistic_banking_dataset
)
SELECT customer_id, customer_name, balance, credit_score
FROM customer_scores
WHERE balance_bucket = 1 AND credit_bucket = 1;

-- 44. Detect data quality issues (NULLs, duplicates, invalid values)
WITH checks AS (
    SELECT r.*, COUNT(*) OVER (PARTITION BY customer_id) AS id_count
    FROM realistic_banking_dataset r
)
SELECT customer_id, customer_name,
       CASE WHEN customer_id IS NULL THEN 'Missing customer ID'
            WHEN id_count > 1 THEN 'Duplicate customer ID'
            WHEN customer_name IS NULL OR balance IS NULL
                 OR credit_score IS NULL OR age IS NULL THEN 'Missing value'
            WHEN balance < 0 THEN 'Invalid balance'
            WHEN credit_score NOT BETWEEN 300 AND 900 THEN 'Invalid credit score'
            WHEN age < 18 OR age > 100 THEN 'Invalid age'
            ELSE 'Valid'
       END AS data_quality_status
FROM checks;

-- 45. Create ranking dashboard query for top customers per branch
WITH customer_ranking AS (
    SELECT branch, customer_id, customer_name, balance, credit_score,
           DENSE_RANK() OVER (PARTITION BY branch ORDER BY balance DESC) AS customer_rank
    FROM realistic_banking_dataset
)
SELECT * FROM customer_ranking
WHERE customer_rank <= 10
ORDER BY branch, customer_rank;

-- 46. Analyze correlation trend between credit_score and loan_amount
SELECT CASE WHEN credit_score < 600 THEN 'Poor'
            WHEN credit_score < 700 THEN 'Fair'
            WHEN credit_score < 800 THEN 'Good'
            ELSE 'Excellent'
       END AS credit_category,
       COUNT(*) AS customers,
       ROUND(AVG(loan_amount), 2) AS avg_loan_amount
FROM realistic_banking_dataset
GROUP BY credit_category
ORDER BY avg_loan_amount DESC;

-- 47. Find customers who should be flagged for loan default risk
WITH risk_analysis AS (
    SELECT customer_id, customer_name, balance, loan_amount, credit_score,
           loan_amount / NULLIF(balance, 0) * 100 + (850 - credit_score) AS risk_score
    FROM realistic_banking_dataset
    WHERE loan_amount > 0
)
SELECT customer_id, customer_name, balance, loan_amount, credit_score,
       ROUND(risk_score, 2) AS risk_score,
       DENSE_RANK() OVER (ORDER BY risk_score DESC) AS risk_rank
FROM risk_analysis;

-- 48. Calculate branch growth rate based on account openings year-wise
WITH yearly AS (
    SELECT branch, YEAR(account_open_date) AS opening_year, COUNT(*) AS accounts_opened
    FROM realistic_banking_dataset
    GROUP BY branch, opening_year
),
with_prev AS (
    SELECT branch, opening_year, accounts_opened,
           LAG(accounts_opened) OVER (PARTITION BY branch ORDER BY opening_year) AS prev_year_accounts
    FROM yearly
)
SELECT *,
       ROUND((accounts_opened - prev_year_accounts) * 100.0 / prev_year_accounts, 2) AS growth_rate_pct
FROM with_prev;

-- 49. Identify customers contributing most to transaction volume vs balance mismatch
WITH contribution AS (
    SELECT customer_id, customer_name, balance, transaction_count,
           transaction_count * 100.0 / SUM(transaction_count) OVER () AS transaction_pct,
           balance * 100.0 / SUM(balance) OVER () AS balance_pct
    FROM realistic_banking_dataset
)
SELECT customer_id, customer_name, balance, transaction_count,
       ROUND(transaction_pct, 4) AS transaction_pct,
       ROUND(balance_pct, 4) AS balance_pct,
       DENSE_RANK() OVER (ORDER BY transaction_pct - balance_pct DESC) AS mismatch_rank
FROM contribution;

-- 50. Build a query to generate a complete customer profile summary
WITH customer_profile AS (
    SELECT customer_id, customer_name, age, balance, loan_amount, credit_score, account_open_date,
           ROUND(loan_amount / NULLIF(balance, 0), 2) AS loan_utilization_ratio,
           balance * 0.6 + credit_score * 0.4 AS profile_score
    FROM realistic_banking_dataset
)
SELECT *,
       DENSE_RANK() OVER (ORDER BY profile_score DESC) AS overall_customer_rank,
       CASE WHEN profile_score >= 50000 THEN 'Premium'
            WHEN profile_score >= 25000 THEN 'Gold'
            ELSE 'Standard'
       END AS customer_tier
FROM customer_profile;
