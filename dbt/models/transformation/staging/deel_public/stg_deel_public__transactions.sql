-- stg_deel_public__transactions.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'transaction_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        t.id as transaction_id,
        t.user_id as profile_id,
        t.contract_id,
        t.advance_id,
        t.item_id,
        t.deel_card_tx_id,
        t.repayment_id,

        -- Strings
        t.transaction_type,

        t.currency,
        t.pending,

        -- Numerics
        t.amount,

        -- Booleans

        -- Timestamps
        completed_at,
        t.created_at,
        t.updated_at,
        t.deleted_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_public', 'transaction') }} as t
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
