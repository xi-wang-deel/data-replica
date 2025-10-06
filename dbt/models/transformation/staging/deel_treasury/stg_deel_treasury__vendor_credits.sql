-- stg_deel_treasury__vendor_credits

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
        id as vendor_credit_id,
        netsuite_id,
        vendor_id,
        vendor_payment_id,
        deel_legal_entity_id,
        -- Strings
        memo,
        currency,
        -- Numerics
        exchange_rate,
        amount_total,
        amount_unapplied,
        -- Booleans
        _fivetran_deleted,
        -- Dates
        issued_at,
        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced
        -- Semi-structured data
    from
        {{ source('deel_treasury', 'vendor_credits') }}
    where not _fivetran_deleted
)

select *
from final
