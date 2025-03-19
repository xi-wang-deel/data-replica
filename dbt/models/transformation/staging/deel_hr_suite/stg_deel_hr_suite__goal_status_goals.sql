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
        updated_at,
        created_at,
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'goal_status_goals') }}
    where _fivetran_deleted = false
)

select *
from final
