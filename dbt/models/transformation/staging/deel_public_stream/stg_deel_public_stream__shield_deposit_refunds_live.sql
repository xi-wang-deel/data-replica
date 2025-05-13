-- stg_deel_public_stream__shield_deposit_refunds_live

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source']
  )
}}

with final as (
    select
        -- Primary Key
        id as shield_deposit_refund_id,

        -- IDs
        paid_at,
        shielded_invoice_id,
        msa_invoice_id,
        hourly_report_id,
        credit_note_id,
        contract_id,
        client_method_id,
        id,

        -- Strings
        currency,
        "_meta/op" as meta_op,
        payment_currency,
        refund_status,

        -- Numerics
        payment_amount,
        total,

        -- Booleans
        refunded_off_platform,

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        updated_at,
        created_at,
        flow_published_at

    from {{ source('deel_public_stream', 'shield_deposit_refunds_live') }}
    where "_meta/op" != 'd'
)

select *
from final
