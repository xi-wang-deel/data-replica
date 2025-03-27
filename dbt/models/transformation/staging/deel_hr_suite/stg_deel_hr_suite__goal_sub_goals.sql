-- stg_deel_hr_suite__goal_sub_goals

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
        id as goal_sub_goal_id,

        -- IDs
        sub_goal_id,
        goal_id,
        sub_goal_weight_updated_by_hris_organization_user_id,

        -- Strings

        -- Numerics
        sub_goal_weight,

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at,
        _fivetran_synced,
        created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'goal_sub_goals') }}
    where _fivetran_deleted = false
)

select *
from final
