{{ config(
    materialized = 'table',
    schema = 'vitally',
    unique_key = 'vitally_churn_monthly_id',
    tags = ['hourly', 'success']
) }}

-- Description:
-- This table is designed to track churn reasons generated in vitally by month.
-- The purpose of this table is to aggregate churn reasons to a level that can be joined to our churn analytics.

with monthly_records as (
    select
        date_trunc(month, date) as month, -- group the date by month
        organization_id,
        churned_reason,
        churned_sub_reason,
        count(*) as count_rows -- count the number of rows per month that an organization had a specific combination of churn reason/sub-reason
    from
        {{ ref('vitally_churn_daily') }}
    group by 1,2,3,4
    qualify row_number() over (partition by month,organization_id order by count_rows desc) = 1 -- order by count of rows and grab the most frequent combination or reasons
)

select
    {{ dbt_utils.surrogate_key(['month', 'organization_id']) }} as vitally_churn_monthly_id,
    month,
    organization_id,
    churned_reason,
    churned_sub_reason
from
    monthly_records -- use the CTE above to pull the most frequent monthly record per org