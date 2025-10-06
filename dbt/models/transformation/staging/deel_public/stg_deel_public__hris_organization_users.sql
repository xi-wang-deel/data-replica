-- stg_deel_public__hris_organization_users

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as hris_organization_user_id,
        -- IDs
        last_user_id,
        hris_profile_id,
        organization_id,
        last_hris_profile_id,
        user_id,
        last_profile_id,
        profile_id,

        -- Strings
        type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at,
        deactivated_at::timestamp_tz as deactivated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_public_stream', 'hris_organization_users') }}
    where "_meta/op" != 'd'
)

select *
from final
