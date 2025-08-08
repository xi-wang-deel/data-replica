-- sales_crediting_bookings.sql
{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales',
    tags = ['hourly']
) }}

with final as (
    select * from {{ ref('stg_deel_public__my_sales_bookings_modifiers') }}
)

select * from final
