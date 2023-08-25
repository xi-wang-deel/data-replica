-- stg_deel_treasury__transaction.sql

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
        id as transaction_id,
        user_id as profile_id,
        contract_id,
        advance_id,
        item_id,
        deel_card_tx_id,
        repayment_id,
        -- Strings
        transaction_type,
        currency,
        -- Numerics
        amount,
        -- Booleans
        pending,
        -- Dates
        -- Timestamps
        deleted_at,
        completed_at,
        created_at,
        updated_at,
        _fivetran_synced
        -- Semi-structured data
    from
        {{ source('deel_public', 'transaction') }}
    where not _fivetran_deleted
    and deleted_at is null
)

select *
from final
