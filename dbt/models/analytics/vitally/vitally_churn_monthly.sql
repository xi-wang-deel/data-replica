{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "vitally",
    tags = ["hourly", "success"]
) }}

-- This query will reference the vitally churn history table
-- We count the number of rows per month that an organization had a specific combination of churn reason/sub-reason
-- With this count of records per combination, we grab the most frequent within a month
-- Note, the base table only contains records where the value is NOT NULL
with monthly_records as (
    select
        date_trunc(month, date) as month,
        organization_id,
        churned_reason,
        churned_sub_reason,
        count(*) as count_rows
    from
        {{ ref('vitally_churn_history') }}
    group by 1,2,3,4
    qualify row_number() over (partition by month,organization_id order by count_rows desc) = 1
)

select
    month,
    organization_id,
    churned_reason,
    churned_sub_reason
from
    monthly_records