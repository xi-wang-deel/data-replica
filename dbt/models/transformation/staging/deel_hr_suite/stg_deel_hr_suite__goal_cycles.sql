-- stg_deel_hr_suite__goal_cycles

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
        id as goal_cycle_id,

        -- IDs
        organization_id,
        created_by_hris_organization_user_id,

        -- Strings
        richtext_description,
        title,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at::timestamp_tz as updated_at,
        draft_starts_at::timestamp_tz as draft_starts_at,
        active_starts_at::timestamp_tz as active_starts_at,
        created_at::timestamp_tz as created_at,
        ends_at::timestamp_tz as ends_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite_stream', 'goal_cycles') }}
    where "_meta/op" != 'd'
)

select *
from final
