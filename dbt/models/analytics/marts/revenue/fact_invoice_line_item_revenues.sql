--fact_invoice_line_item_revenues.sql
{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'revenue',
    tags = ['daily'],
) }}

with base as (
    select * from {{ ref('int_standard_line_item_revenues') }}
    union all
    select * from {{ ref('int_deferred_line_item_revenues') }}
    union all
    select * from {{ ref('int_rev_eor_monthly_fee') }}
)
    select * from base

