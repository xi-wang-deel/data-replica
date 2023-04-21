{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_invoicing',
    tags = ['deel_invoicing','hourly']
  )
}}


select

    -- IDs
    line_item_id,
    invoice_id,

    -- Strings
    item_type,
    unit_type,
    tax_type,
    item_description,


    -- Numerics
    tax_amount,
    quantity,
    tax_rate,
    total,
    sub_total,
    price_per_unit,

    -- Booleans

    -- Dates

    -- Timestamps
    created_at,
    updated_at

    -- Semi-structured data

from {{ ref('stg_deel_invoicing__line_item') }}
