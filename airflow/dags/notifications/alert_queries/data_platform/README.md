# Data Platform Slack Notifications

This document outlines various data integrity checks and automated Slack notifications set up to monitor the performance and health of our data platform. These checks help identify issues and alert the @data-platform teams in a timely manner. Below is a brief summary of the different alerts.

## Query Details

### Run Time Performance (Weekly)
* **Purpose:** Evaluate the runtime performance of our dbt models on a weekly basis.
* **Threshold:** Identify models that have had over a 25% increase in runtime in the last 7 days, compared to the average last 30 days. Only consider models with a runtime over 3 mins.
* **Query:** [dbt_worst_performers](dbt_worst_performers.sql)
* **Alert Output:**
<img width="602" alt="Screenshot 2024-11-07 at 12 06 39 PM" src="https://github.com/user-attachments/assets/b94231e8-1e89-417e-8cb8-173ebb4725f9">

### Core Revenue Comparison (Daily)
* **Purpose:** Compare the intermediate SSOT with the incremental metrics table to alert to large differences.
* **Threshold:** Only report for instances where the difference is over 10K.
* **Query:** [core_revenue_qc_comparison](core_revenue_qc_comparison.sql)
* **Alert Output:**
<img width="606" alt="Screenshot 2024-11-07 at 12 06 30 PM" src="https://github.com/user-attachments/assets/339de391-52e1-4295-8b68-ddd941b386bc">

### Fivetran MAR Increase (Daily)
* **Purpose:** Track the daily increase in Monthly Active Rows.
* **Threshold:** We report any table with 10M MAR or greater, in which there was a 25% increase day over day.
* **Query:** [fivetran_mar_delta_over_25_perc](fivetran_mar_delta_over_25_perc.sql)
* **Alert Output:** **Note the example uses a different MAR threshold for the purpose of presenting a screenshot.
<img width="830" alt="Screenshot 2024-11-07 at 12 06 20 PM" src="https://github.com/user-attachments/assets/2382d5b1-7754-4e51-9e61-423c42b391cc">

### On Call Summary (Weekly)
* **Purpose:** Send a summary of the previous week's DAG results, as well as the assignment information for the following week's AE Pipeline Coverage.
* **Threshold:** 
* **Query:** [on_call_weekly_summary](on_call_weekly_summary.sql)
* **Alert Output:**
<img width="734" alt="Screenshot 2024-11-07 at 11 57 40 AM" src="https://github.com/user-attachments/assets/edd7e684-8349-4956-be02-5d9c3d102ee1">

### Snowflake Admin Usage (Daily)
* **Purpose:** Scans through admin query usage to output aggregate count of queries per user.
* **Threshold:** Outputs usage for yesterday only, accounts for non-client generated queries
* **Query:** [snowflake_admin_usage](snowflake_security/snowflake_admin_usage.sql)
* **Alert Output:**
<img width="724" alt="Screenshot 2024-11-07 at 11 58 08 AM" src="https://github.com/user-attachments/assets/fadb8763-9b77-468c-b6a1-3ba252b675ea">

### Snowflake CRUD Usage (Daily)
* **Purpose:** Table output contains users, database, and CRUD statements executed, along with the aggregate query count. 
  * This will only check for a specified list of databases: [`ANALYTICS`, `TRANSFORMATION`, `RAW`, `OUTBOUND_INTEGRATIONS`, `PEOPLE ANALYTICS`, `PEOPLE_ANALYTICS_RAW`]
  * This will ggregate for certain query types: [`DROP VIEW`, `DROP SCHEMA`, `DROP TABLE`, `DROP DATABASE`, `UPDATE`, `DELETE`]
* **Threshold:** Outputs usage for yesterday only
* **Query:** [snowflake_crud_usage](snowflake_security/snowflake_crud_usage.sql)
* **Alert Output:**
<img width="775" alt="Screenshot 2024-11-07 at 12 03 49 PM" src="https://github.com/user-attachments/assets/7e733738-f05e-43de-9b58-9694ab35bc01">

### Snowflake Warehouse Change (Daily)
* **Purpose:** Scans Snowflake warehouse to check for warehouse state change, comparing the current state to the values set on `raw.security_monitoring.account_warehouse_configurations`
* **Threshold:** Checks for yesterday only
* **Query:** [snowflake_warehouse_change](snowflake_security/snowflake_warehouse_change.sql)
* **Alert Output:**
<img width="690" alt="Screenshot 2024-11-07 at 11 59 13 AM" src="https://github.com/user-attachments/assets/b44d24f3-d5b1-4f43-9423-8cf0182bddc0">

### Snowflake Warehouse Alter (Daily)
* **Purpose:** Scans Snowflake warehouse history to check for `alter warehouse` statements.
* **Threshold:** Checks for yesterday only
* **Query:** [snowflake_warehouse_change](snowflake_security/snowflake_warehouse_alter.sql)
* **Alert Output:**

## Conclusion
Implementing data integrity checks is a crucial step in maintaining the reliability and accuracy of our data at Deel.

If you have any questions or need further clarification, please don't hesitate to reach out to the @data-platform team.
