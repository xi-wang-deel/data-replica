{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

select

    -- IDs
    id as shield_deposit_refund_id,
    contract_id,
    client_method_id,

    -- Strings
    currency,

    -- Numerics
    total,

    -- Booleans
    refunded_off_platform,

    -- Dates

    -- Timestamps
    paid_at,
    created_at,
    updated_at

    -- Semi-structured data

from {{ source('deel_public', 'shield_deposit_refunds') }}
