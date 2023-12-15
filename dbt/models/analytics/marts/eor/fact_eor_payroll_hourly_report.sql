-- fact_eor_payroll_hourly_report.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor']
) }}

with final as (
    select
        payroll_id,
        hourly_report_id
    from {{ ref('stg_deel_public__payroll_hourly_report') }}
)

select *
from final
