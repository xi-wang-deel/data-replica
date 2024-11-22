{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'career_leveling_framework_level_id',
    tags = ['daily', 'engage']
  )
}}

with final as (
    select
        -- IDs
        id as career_leveling_framework_level_id,
        career_leveling_framework_id,

        -- Strings
        name as career_leveling_structure_name,
        label as career_leveling_structure_type,

        -- Numerics
        seniority_level_position,

        -- Dates
        created_at,
        updated_at,

        -- Timestamps
        _fivetran_synced

    from {{ source('zavvy_public', 'career_leveling_framework_levels') }}
    where
        _fivetran_deleted = false
)

select *
from final