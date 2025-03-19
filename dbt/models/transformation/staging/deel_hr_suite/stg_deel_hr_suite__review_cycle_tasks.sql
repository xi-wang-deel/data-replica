-- stg_deel_hr_suite__review_cycle_tasks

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
        id as review_cycle_task_id,

        -- IDs
        review_cycle_hris_organization_user_id,
        organization_id,
        assignment_id,
        owner_hris_organization_user_id,

        -- Strings
        type_slug,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at,
        starts_at,
        created_at,
        ends_at,
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'review_cycle_tasks') }}
    where _fivetran_deleted = false
)

select *
from final
