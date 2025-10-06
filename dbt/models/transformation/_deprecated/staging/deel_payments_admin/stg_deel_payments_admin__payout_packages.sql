-- stg_deel_payments_admin__payout_packages.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_payments_admin',
    tags = ['daily'],
    enabled = false
  )
}}

with final as (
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

    from {{ source('deel_payments_admin', 'payout_packages') }}
    where _fivetran_deleted = false
)

select *
from final
