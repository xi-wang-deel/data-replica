-- stg_deel_hr_suite__development_plan_templates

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
        id as development_plan_templates_id,
        -- IDs
        created_by_hris_organization_user_id,
        published_by_hris_organization_user_id,
        edited_by_hris_organization_user_id,
        organization_id,
        updated_by_hris_organization_user_id,
        duplicated_from_id,

        -- Strings
        status,
        status_slug,
        title,
        richtext_description,

        -- Numerics

        -- Booleans
        is_draft_of_published_template,

        -- Dates

        -- Timestamps
        updated_at,
        created_at,
        published_at,
        archived_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'development_plan_templates') }}
    where _fivetran_deleted = false
)

select *
from final
