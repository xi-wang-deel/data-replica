-- stg_deel_hr_suite__competencies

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
        id as competency_id,

        -- IDs
        organization_id,
        updated_by_hris_organization_user_id,
        created_from_competency_template_id,
        created_by_hris_organization_user_id,

        -- Strings
        title,
        richtext_description,
        visibility_type_slug,

        -- Numerics

        -- Booleans
        is_active,
        is_template,

        -- Dates

        -- Timestamps
        archived_at,
        last_activity_at,
        _fivetran_synced,
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'competencies') }}
    where _fivetran_deleted = false
)

select *
from final
