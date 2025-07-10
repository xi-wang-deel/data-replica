-- deel_it_payroll_report_test.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'customer_analytics',
    tags = ['daily']
) }}

with final as (
    select *
    from {{ ref('italy_amz_eu_template') }}
)

select *
from final
