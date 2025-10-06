-- stg_deel_treasury__vendor_bank_accounts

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
        id as vendor_bank_account_id,
        creator_id,
        vendor_id,
        deel_legal_entity_id,
        payment_method_uuid,
        -- strings
        currency,
        country,
        status,
        -- numerics
        -- booleans
        -- dates
        -- timestamps
        created_at,
        updated_at,
        _fivetran_synced,
        -- semi-structured data
        payment_instructions
    from
        {{ source('deel_treasury', 'vendor_bank_accounts') }}
    where not _fivetran_deleted
)

select *
from final
