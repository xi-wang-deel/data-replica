-- rpt_mobility_report_type_charges.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'unique_key',
    tags = ['daily', 'mobility']
  )
}}

with final as (
    select
        unique_key,
        revenue_date as charge_date,
        invoice_id,
        report_type,
        mobility_type,
        sum(amount_charged_usd) as amount_charged_usd
    from {{ ref('rev_mobility') }}
    group by 1, 2, 3, 4, 5
)

select *
from final
