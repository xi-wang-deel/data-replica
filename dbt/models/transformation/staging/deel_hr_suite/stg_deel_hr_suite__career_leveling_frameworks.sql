-- stg_deel_hr_suite__career_leveling_frameworks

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
        id as career_leveling_framework_id,

        -- IDs
        color_theme_id,
        organization_id,

        -- Strings
        name,
        richtext_description,

        -- Numerics
        position,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        _fivetran_synced,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'career_leveling_frameworks') }}
    where _fivetran_deleted = false
)

select *
from final
