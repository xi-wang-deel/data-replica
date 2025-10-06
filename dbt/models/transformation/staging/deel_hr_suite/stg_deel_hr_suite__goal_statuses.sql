-- stg_deel_hr_suite__goal_statuses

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
        id as goals_status_id,

        -- IDs
        color_theme_id,
        organization_id,

        -- Strings
        label as goal_status_label,
        slug as goal_status_slug,

        -- Numerics
        position,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite_stream', 'goal_statuses') }}
    where "_meta/op" != 'd'
)

select *
from final
