-- stg_deel_hr_suite__goal_status_goals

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
        id as goal_status_goal_id,

        -- IDs
        goal_status_id,
        goal_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite_stream', 'goal_status_goals') }}
    where "_meta/op" != 'd'
)

select *
from final
