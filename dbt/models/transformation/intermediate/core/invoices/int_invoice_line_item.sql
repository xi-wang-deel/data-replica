-- int_invoice_line_item.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['hourly']
  )
}}

with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
),

line_items as (
    select *
    from {{ ref('stg_deel_public__invoice_line_item') }}
),

final as (
    select
        -- IDs
        li.line_item_id,
        li.invoice_id,
        li.report_id,
        li.public_id,
        li.refunded_line_item_id,
        -- strings
        li.type,
        li.sub_description,
        li.description,
        li.unit_type,
        li.tax_type,
        li.original_currency,
        -- numerics
        li.tax_rate,
        li.total,
        li.quantity,
        li.price_per_unit,
        li.original_currency_total,
        iff(li.original_currency in ('USD', 'USDC'), 1, fx.fx_rate) as conversion_rate,
        round(li.original_currency_total / conversion_rate, 2) as amount_usd,
        li.amount_refunded,
        li.markup_percentage,
        -- booleans
        -- dates
        -- timestamps
        li.created_at,
        li.updated_at
        -- Semi-structured data

    from line_items as li
        left join conversion as fx
            on
                li.original_currency = fx.to_currency
                and coalesce(li.created_at, li.updated_at)::date = fx.conversion_date
)

select *
from final
