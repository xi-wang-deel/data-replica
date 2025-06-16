-- stg_deel_hr_suite__actionable_learning_program_resources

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
        id as actionable_learning_program_resources_id,
        -- IDs
        assignment_id,
        recipient_hris_organization_user_id,
        learning_program_resource_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        due_at,
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'actionable_learning_program_resources') }}
    where _fivetran_deleted = false
)

select *
from final
