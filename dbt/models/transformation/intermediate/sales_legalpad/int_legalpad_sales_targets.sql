-- int_legalpad_sales_targets.sql

{{
  config(
    materialized = 'view',
    schema = 'sales_legalpad',
    tags = ['legalpad']
  )
}}

with final as (
    select
        month as date,
        cast(ae_headcount as integer) as ae_headcount,
        cast(nrr_per_ae as float) as nrr_per_ae,
        cast(arr_per_ae as float) as arr_per_ae
    from
        {{ ref("legalpad_2023_sales_forecasts") }}
)

select *
from final
