-- stg_deel_hr_suite__goal_progresses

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
        id as goal_progress_id,

        -- IDs
        created_by_hris_organization_user_id,
        goal_id,
        goal_progress_config_id,

        -- Strings
        value,

        -- Numerics
        normalized_value_percentage,

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced,
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'goal_progresses') }}
    where _fivetran_deleted = false
)

select *
from final
