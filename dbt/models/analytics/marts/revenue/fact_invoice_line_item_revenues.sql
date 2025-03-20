--fact_invoice_line_item_revenues.sql
{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'revenue',
    tags = ['daily'],
) }}

select * from {{ ref('int_standard_line_items_revenues') }}
