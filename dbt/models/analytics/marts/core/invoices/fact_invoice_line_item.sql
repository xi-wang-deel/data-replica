-- fact_invoice_line_item.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    tags = ['hourly', 'invoices']
) }}

with final as (
    select * from {{ ref('int_invoice_line_item') }}
)

select *
from final
