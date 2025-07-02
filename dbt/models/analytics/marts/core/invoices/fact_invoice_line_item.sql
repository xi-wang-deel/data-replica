-- fact_invoice_line_item

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    tags = ['hourly', 'invoices']
) }}

with final as (
    select
        -- IDs
        line_item_id,
        invoice_id,
        report_id,
        public_id,
        refunded_line_item_id,
        -- strings
        type,
        sub_description,
        description,
        unit_type,
        tax_type,
        original_currency,
        -- numerics
        tax_rate,
        total,
        quantity,
        price_per_unit,
        original_currency_total,
        conversion_rate,
        amount_usd,
        amount_refunded,
        markup_percentage,
        -- booleans
        -- dates
        -- timestamps
        created_at,
        updated_at
        -- Semi-structured data

    from
        {{ ref('int_invoice_line_item') }}
)

select *
from final
