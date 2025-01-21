-- fact_payroll_settings_activity_daily.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['daily']
) }}

with final as (
    select *
    from {{ ref('int_payroll_settings_activity_daily') }}
)

select *
from final
