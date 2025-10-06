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
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite_stream', 'development_plan_template_actions') }}
    where "_meta/op" != 'd'
)

select *
from final
