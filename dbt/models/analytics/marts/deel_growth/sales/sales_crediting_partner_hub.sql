-- sales_crediting_partner_hub
{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales',
    tags = ['daily']
) }}

with final as (
    select * from {{ ref('int_sales_crediting_partner_hub') }}
)

select * from final