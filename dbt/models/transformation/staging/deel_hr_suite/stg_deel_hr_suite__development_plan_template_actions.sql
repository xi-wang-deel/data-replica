-- stg_deel_hr_suite__development_plan_template_actions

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

        -- IDs
        id as development_plan_template_actions_id,
        development_plan_template_id,

        -- Strings
        richtext_description,

        -- Numerics
        position,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'development_plan_template_actions') }}
    where _fivetran_deleted = false
)

select *
from final
