{{
  config(
    materialized = 'view',
    unique_key = 'payout_package_id',
    schema = 'deel_payments_admin',
    tags = ['daily']
  )
}}

select
    -- IDs
    payout_package_id,
    reference,

    -- Strings
    package_name,

    -- Numerics

    -- Booleans
    is_ocp,

    -- Dates

    -- Timestamps
    created_at,
    updated_at

    -- Semi-structured data

from {{ ref('stg_deel_payments_admin__payout_packages') }}
