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
        slug,
        label,

        -- Numerics
        position,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'goal_statuses') }}
    where _fivetran_deleted = false
)

select *
from final
