-- stg_deel_hr_suite__role_card_levels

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
        id as role_card_level_id,

        -- IDs
        role_card_id,
        updated_by_hris_organization_user_id,
        created_by_hris_organization_user_id,
        career_leveling_framework_level_id,

        -- Strings
        richtext_description,
        name,
        label,

        -- Numerics
        seniority_level_position,
        position,

        -- Booleans

        -- Dates

        -- Timestamps
        deleted_at,
        _fivetran_synced,
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'role_card_levels') }}
    where _fivetran_deleted = false
)

select *
from final
