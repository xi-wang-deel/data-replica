-- stg_deel_treasury__vendor_bills

{{
  config(
    materialized = 'view',
    schema = 'deel_treasury',
    tags = ['hourly']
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
        creator_id,
        reviewer_id,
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
        posting_period,
        -- Timestamps
        issued_at,
        created_at,
        reviewed_at,
        updated_at,
        _fivetran_synced
        -- Semi-structured data

    from
        {{ source('deel_treasury', 'vendor_bills') }}
    where _fivetran_deleted = false
)

select *
from final
