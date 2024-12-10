-- int_sales_crediting_arr_union.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['hourly']
) }}

with final as (
    select * from {{ ref('int_sales_crediting_arr_core') }}
    union all
    select * from {{ ref('int_sales_crediting_arr_contract_based') }}
    union all
    select * from {{ ref('int_sales_crediting_arr_revenue_based') }}
    union all
    select * from {{ ref('int_sales_crediting_arr_incremental_based') }}
)

select * from final where crediting_date >= '2024-12-07' -- date used to be the day after the finalised November comp run
