-- stg_deel_treasury__vendor_bills

{{
  config(
    materialized = 'view',
    schema = 'deel_treasury',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as vendor_bill_id,
        netsuite_id,
        vendor_id,
        vendor_payment_id,
        deel_legal_entity_id,
        -- Strings
        status,
        currency,
        memo,
        reference,
        -- Numerics
        amount_total,
        exchange_rate,
        -- Booleans
        -- Dates
        due_date,
        -- Timestamps
        issued_at,
        created_at,
        updated_at,
        _fivetran_synced
        -- Semi-structured data

    from
        {{ source('deel_treasury', 'vendor_bills') }}
    where not _fivetran_deleted
)

select *
from final
