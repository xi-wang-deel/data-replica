-- stg_deel_hr_suite__hris_organization_user_development_plan_action_items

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
        id as development_plan_action_item_id,
        -- IDs
        development_plan_template_action_item_id,
        hris_organization_user_development_plan_id,

        -- Strings
        richtext_description,
        status,

        -- Numerics
        position,

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at,
        created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'hris_organization_user_development_plan_action_items') }}
    where _fivetran_deleted = false
)

select *
from final
