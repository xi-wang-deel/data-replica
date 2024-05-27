-- sorted_expenses.sql
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sorted_public',
    tags = ['sorted','hourly']
  )
}}

select
    -- IDs
    expense_id,
    business_id,
    recurring_activity_id,

    -- Strings
    description,
    supplier_country_code,
    category,
    currency,

    -- Booleans

    -- Dates

    -- Numerics
    total_amount,
    conversion_rate_total_amount,
    total_amount_usd,

    -- Timestamps
    expense_date,
    created_at,
    updated_at

from {{ ref('int_sorted_public_expenses') }}
