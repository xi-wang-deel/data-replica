{{
  config(
    materialized = 'view',
    schema = 'deel_payments_admin',
    tags = ['daily']
  )
}}

select
    -- IDs
    id::int as payout_package_id,
    reference::text as reference,

    -- Strings
    name::text as package_name,

    -- Numerics

    -- Booleans
    (name ilike '%OCP%')::boolean as is_ocp,

    -- Dates

    -- Timestamps
    created_at::timestamp_ntz as created_at,
    updated_at::timestamp_ntz as updated_at

    -- Semi-structured data

from {{ active_snapshot('deel_payments_admin__payout_packages_snapshot') }}
