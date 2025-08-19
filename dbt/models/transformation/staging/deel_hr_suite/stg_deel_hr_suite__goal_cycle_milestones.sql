-- stg_deel_hr_suite__goal_cycle_milestones.sql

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
        id as goal_cycle_milestone_id,
        -- IDs
        goal_cycle_id,
        created_by_hris_organization_user_id,

        -- Strings
        name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        ends_at::timestamp_tz as ends_at,
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at,
        starts_at::timestamp_tz as starts_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite_stream', 'goal_cycle_milestones') }}
    where "_meta/op" != 'd'
)

select *
from final
