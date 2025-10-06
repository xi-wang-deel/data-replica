-- stg_deel_wallets__transactions

{{
  config(
    materialized = 'view',
    schema = 'deel_wallets',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        id as transaction_id,
        operation_id,
        wallet_id,
        transaction_group_id,
        transaction_reference,
        idempotency_key,
        provider_reference,

        -- Strings
        tx_type,
        transaction_type,
        operation_key,
        state,
        currency,

        -- Numerics
        amount::number as amount,

        -- Booleans

        -- Dates

        -- Timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,

        -- Semi-structured data
        parse_json(metadata::varchar) as metadata

        -- Other

    from {{ source('deel_wallets_stream', 'transactions') }}
    where "_meta/op" != 'd'
)

select *
from final
