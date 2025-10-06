-- scorecard_salesforce_users_daily.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'sales_scorecard',
    tags = ['salesforce']
) }}

with final as (
    select *
    from {{ ref('int_salesforce_users_daily') }}
    where partition_date >= '2024-01-01'
)

select *
from final

