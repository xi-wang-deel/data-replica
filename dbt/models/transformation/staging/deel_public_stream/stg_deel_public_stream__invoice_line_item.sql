-- stg_deel_public_stream__invoice_line_item

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id as line_item_id,

        -- IDs
        fee_line_item_id,
        public_id,
        refunded_line_item_id,
        invoice_id,
        report_id,
        idempotency_key,

        -- Strings
        tax_type,
        "_meta/op" as meta_op,
        description,
        sub_description,
        unit_type,
        original_currency,
        type,

        -- Numerics
        ordering_key,
        amount_refunded,
        quantity,
        tax_rate,
        price_per_unit,
        original_currency_total,
        total,

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data
        metadata,


        -- Other
        created_at,
        flow_published_at,
        updated_at,
        deleted_at

    from {{ source('deel_public_stream', 'invoice_line_item') }}
    where
        meta_op != 'd'
        and deleted_at is null
)

select *
from final
