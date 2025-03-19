-- stg_deel_hr_suite__career_leveling_framework_levels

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
        id as career_leveling_framework_level_id,

        -- IDs
        career_leveling_framework_id,

        -- Strings
        richtext_description,
        label,
        name,

        -- Numerics
        seniority_level_position,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        _fivetran_synced,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'career_leveling_framework_levels') }}
    where _fivetran_deleted = false
)

select *
from final
