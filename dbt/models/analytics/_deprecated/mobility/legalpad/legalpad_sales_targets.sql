-- legalpad_sales_targets.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales_legalpad',
    unique_key = 'date',
    enabled = false,
    tags = ['legalpad']
  )
}}

with final as (
    select
        month as date,
        cast(ae_headcount as integer) as ae_headcount,
        cast(nrr_per_ae as float) as nrr_per_ae,
        cast(arr_per_ae as float) as arr_per_ae,
        nrr_per_ae * ae_headcount as total_nrr_target,
        arr_per_ae * ae_headcount as total_arr_target,
        arr_per_ae + nrr_per_ae as total_revenue_target
    from
        {{ ref("legalpad_2023_sales_forecasts") }}
)

select *
from final
