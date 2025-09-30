-- fact_safeguard_payroll_cycles.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['daily']
) }}

with final as (
    select *
    from {{ ref('stg_google_sheets_deel__safeguard_payroll_cycles') }}
)

select *
from final
