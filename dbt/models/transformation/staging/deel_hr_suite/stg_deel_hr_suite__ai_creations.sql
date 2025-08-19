-- stg_deel_hr_suite__ai_creations

{{
  config(
    materialized = 'view',
    schema = 'deel_hr_suite',
    unique_key = 'ai_creation_id',
    tags = ['daily', 'deel_hr_suite', 'engage']
  )
}}

with final as (
    select
        -- IDs
        id as ai_creation_id,
        ai_creatable_id,
        ai_creatable_zavvy_id as ai_creatable_engage_id,
        ai_creation_request_id,

        -- Strings
        ai_creatable_type,
        status_slug,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_hr_suite_stream', 'ai_creations') }}
    where
        "_meta/op" != 'd'
)

select *
from final
