-- stg_deel_ats__interview_plans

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
        id as interview_plans_id,

        -- IDs
        organization_id,

        -- Strings
        richtext_description,
        title,
        status_enum,

        -- Numerics

        -- Booleans
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced,
        created_at::timestamp_tz as created_at,
        deleted_at::timestamp_tz as deleted_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_ats_stream', 'interview_plans') }}
    where "_meta/op" != 'd'
)

select *
from final
