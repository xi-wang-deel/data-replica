-- stg_deel_public__organization_christmas_early_payout.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id::string as organization_christmas_early_payout_id,
        organization_id::string as organization_id,
        profile_id::string as profile_id,

        -- Strings
        year as early_payout_adoption_year,

        -- Numerics

        -- Booleans
        opt_in as is_early_payout_adopted,

        -- Dates

        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at

        -- Semi-structured data

    from {{ source('deel_public', 'organization_christmas_early_payout') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
