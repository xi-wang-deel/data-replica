-- int_invoice_line_item.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['hourly']
  )
}}

with line_items as (
    select *
    from {{ ref('stg_deel_public__invoice_line_item') }}
),

invoice_base as (
    {{ dbt_utils.union_relations([
        ref('int_child_invoices'),
        ref('int_credit_notes'),
        ref('int_payment_statements'),
        ref('int_refund_statements')
    ]) }}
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
        coalesce(li.original_currency, ib.currency) as original_currency,
        li.billable_unit_key,
        li.billable_unit_value,
        -- numerics
        li.tax_rate,
        li.total,
        li.quantity,
        li.price_per_unit,
        coalesce(li.original_currency_total, li.total) as original_currency_total,
        ib.conversion_rate,
        round(li.total / ib.conversion_rate, 2) as amount_usd,
        li.amount_refunded,
        li.markup_percentage,
        -- booleans
        -- dates
        li.date_service_start,
        li.date_service_end,
        -- timestamps
        li.created_at,
        li.updated_at
        -- Semi-structured data

    from line_items as li
        left join invoice_base as ib
            on li.invoice_id = ib.invoice_id
)

select *
from final
