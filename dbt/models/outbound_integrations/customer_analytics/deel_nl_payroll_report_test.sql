-- deel_nl_payroll_report_test.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'customer_analytics',
    tags = ['daily']
) }}

with final as (
    select *
    from {{ ref('netherlands_amz_eu_template') }}
)

select *
from final
