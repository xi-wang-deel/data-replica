-- stg_deel_public__auto_withdrawals

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as auto_withdrawal_id,
        -- IDs
        invoice_tx_id,
        -- Strings
        -- Numerics
        retries_count,

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        updated_at,
        created_at,
        withdrawn_at

    from {{ source('deel_public_stream', 'auto_withdrawals') }}
    where deleted_at is null
)

select *
from final
