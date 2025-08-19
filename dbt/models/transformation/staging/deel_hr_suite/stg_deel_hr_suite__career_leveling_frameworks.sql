-- stg_deel_hr_suite__career_leveling_frameworks

{{
  config(
    materialized = 'view',
    schema = 'deel_hr_suite',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as career_leveling_framework_id,

        -- IDs
        color_theme_id,
        organization_id,

        -- Strings
        name,
        richtext_description,

        -- Numerics
        position,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite_stream', 'career_leveling_frameworks') }}
    where "_meta/op" != 'd'
)

select *
from final
