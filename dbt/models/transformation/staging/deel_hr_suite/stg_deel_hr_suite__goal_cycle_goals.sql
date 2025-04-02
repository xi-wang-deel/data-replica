-- stg_deel_hr_suite__goal_cycle_goals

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
        id as goal_cycle_goal_id,

        -- IDs
        goal_cycle_id,
        goal_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'goal_cycle_goals') }}
    where _fivetran_deleted = false
)

select *
from final
