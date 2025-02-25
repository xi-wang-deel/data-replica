-- stg_deel_ats__organization_features

{{
  config(
    materialized = 'view',
    schema = 'deel_ats',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as organization_features_id,

        -- IDs
        feature_id,
        organization_id,
        created_by_hris_organization_user_id,

        -- Strings

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        updated_at,
        deleted_at,
        created_at,
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_ats', 'organization_features') }}
    where _fivetran_deleted = false
)

select *
from final
