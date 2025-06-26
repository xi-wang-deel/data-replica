-- sales_crediting_new_logos.sql
{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales',
    tags = ['hourly']
) }}

with final as (
    select * from {{ ref('int_sales_crediting_new_logos_live_outbound') }}
)

select * from final
