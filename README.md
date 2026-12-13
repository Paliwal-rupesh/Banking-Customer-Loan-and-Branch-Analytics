# Banking Customer, Loan and Branch Analytics

A SQL project on customer-level banking data. It answers business questions for bank management: who the high-value customers are, how balances and loans are spread across branches, which customers look risky, and how account openings change over time.

## Dashboard

![Project summary: 49 business questions answered across 6 areas](dashboard.png)

*Project scope at a glance: business questions answered by area.*

## Project overview

The project translates 49 business questions into SQL analysis covering customer value, deposits, credit risk, branch performance, growth and data quality. The queries are in [banking_data_analysis.sql](banking_data_analysis.sql).

**Tools:** MySQL

## Dataset

One table, `realistic_banking_dataset`, with 11 columns. The data file is not included in this repository.

| Group | Columns |
|---|---|
| Customer | `customer_id`, `customer_name`, `age`, `gender` |
| Account | `branch`, `account_type`, `balance`, `account_open_date` |
| Credit and activity | `loan_amount`, `credit_score`, `transaction_count` |

## Business questions covered

Question numbers match the SQL script.

| Module | Questions |
|---|---|
| **A. Customer segmentation and behaviour** | Q1 top customers per branch, Q8 above-average activity, Q9 inactive customers, Q11 age distribution, Q12 high balance and high loan, Q13 high credit score without loan, Q20 long-standing active customers, Q21 balance above loan, Q22 borrowers with low activity, Q23 loan by age group, Q24 unusually high activity, Q26 value segments, Q32 churn risk, Q42 lifetime value proxy, Q43 premium eligibility, Q45 ranking dashboard query, Q50 customer profile |
| **B. Balances and deposits** | Q2 deposits vs loans, Q4 below branch average, Q14 branch share of balance, Q17 top and bottom 5%, Q18 Savings vs Current, Q25 median balance, Q29 Pareto analysis, Q34 above branch average, Q40 balance outliers, Q49 activity vs balance mismatch |
| **C. Loans and credit risk** | Q3 loan penetration, Q5 credit score by loan status, Q7 loan to non-loan ratio, Q15 below-average credit score, Q27 risk profile, Q33 loan utilisation, Q37 branch risk exposure, Q46 credit score vs loan amount, Q47 default risk flags |
| **D. Branch performance** | Q6 high-value customers, Q10 transaction activity, Q16 top loan branches, Q19 lowest credit score, Q28 rankings within branch, Q39 credit score distribution, Q41 composite score |
| **E. Growth and trends** | Q30 rolling transaction average, Q35 monthly acquisition, Q36 yearly cohorts, Q48 branch growth |
| **F. Data quality** | Q31 duplicate customers, Q44 missing and invalid values |

## Assumptions and limitations

- "Active" means 10 or more transactions.
- The composite branch score weights balance 70% and transactions 30%.
- Lifetime value and default risk scores are simple proxies, not validated models.
- There are no transaction dates, so sudden spikes in transactions (Q38) cannot be analysed.

## Author

**[Your Name]** | [GitHub](https://github.com/your-username) | [LinkedIn](https://www.linkedin.com/in/your-profile)
