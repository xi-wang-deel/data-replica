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
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        updated_at::timestamp_tz as updated_at,
        deleted_at::timestamp_tz as deleted_at,
        created_at::timestamp_tz as created_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_ats_stream', 'organization_features') }}
    where "_meta/op" != 'd'
)

select *
from final
