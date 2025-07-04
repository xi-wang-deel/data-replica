-- stg_deel_hr_suite__hris_organization_user_development_plans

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
        id as hris_organization_user_development_plan_id,
        -- IDs
        development_plan_id,
        organization_id,
        assigned_by_hris_organization_user_id,
        development_plan_template_id,
        assigned_to_hris_organization_user_id,

        -- Strings
        status,
        access_rights,
        title,
        richtext_description,
        status_slug,

        -- Numerics

        -- Booleans
        access_right_settings_enabled,

        -- Dates

        -- Timestamps
        end_date,
        updated_at,
        start_date,
        created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'hris_organization_user_development_plans') }}
    where _fivetran_deleted = false
)

select *
from final
