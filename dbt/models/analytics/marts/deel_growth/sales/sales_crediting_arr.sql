-- sales_crediting_arr.sql
{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales',
    tags = ['hourly']
) }}

with final as (
    select * from {{ ref('int_sales_my_sales_arrs') }}
)

select * from final
