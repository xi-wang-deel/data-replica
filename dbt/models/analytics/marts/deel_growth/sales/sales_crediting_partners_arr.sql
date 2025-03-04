-- sales_crediting_partners_arr.sql
{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales',
    tags = ['hourly']
) }}

with final as (
    select * from {{ ref('int_sales_crediting_partners_arr') }}
)

select * from final
