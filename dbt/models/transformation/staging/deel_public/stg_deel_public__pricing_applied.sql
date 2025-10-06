-- stg_deel_public__pricing_applied.sql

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
        id::int as pricing_applied_id,
        pricing_id::int as pricing_id,
        legal_entity_id::int as legal_entity_id,
        organization_id::int as organization_id,
        team_id::int as team_id,
        creator_id::int as creator_id,
        agreement_id::int as agreement_id,

        -- Strings
        product_type,

        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        pricing_expired_at,
        pricing_expires_at,
        trial_expires_at

        -- Semi structured data

    from {{ source('deel_public', 'pricing_applied') }}
    where
        _fivetran_deleted = false
        and {{ filter_out_test_entity_id('legal_entity_id') }}
)

select *
from final
