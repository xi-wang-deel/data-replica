-- stg_deel_hr_suite__role_cards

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
        id as role_card_id,

        -- IDs
        duplicated_from_id,
        organization_id,
        role_card_group_id,
        career_leveling_framework_id,

        -- Strings
        name,
        visibility_slug,
        richtext_description,
        created_by_hris_organization_user_id,
        -- Numerics
        position,

        -- Booleans
        is_template,

        -- Dates

        -- Timestamps
        deleted_at,
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'role_cards') }}
    where _fivetran_deleted = false
)

select *
from final
