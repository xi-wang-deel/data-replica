-- stg_deel_public__client_balance_transactions.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id::int as client_balance_transaction_id,
        organization_id::int as organization_id,
        item_id::int as item_id,

        -- Strings
        oid::text as client_balance_transaction_oid,
        idempotency_key::text as idempotency_key,
        currency::text as currency,
        type::text as type,

        -- Numerics
        amount::number(12, 2) as amount,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        cancelled_at::timestamp_tz as cancelled_at,
        available_at::timestamp_tz as available_at

        -- Semi-structured data

    from {{ source('deel_public_stream', 'client_balance_transactions') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
