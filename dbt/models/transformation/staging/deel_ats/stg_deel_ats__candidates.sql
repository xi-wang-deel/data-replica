-- stg_deel_ats__candidates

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
        id as candidates_id,
        -- IDs
        organization_id,
        imported_id,
        import_session_id,
        numeric_id,

        -- Strings
        last_name,
        first_name,
        source,
        pic_url,
        email,
        phone_number,
        linkedin_profile_url,

        -- Numerics

        -- Booleans
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        deleted_at::timestamp_tz as deleted_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_ats_stream', 'candidates') }}
    where "_meta/op" != 'd'
)

select *
from final
