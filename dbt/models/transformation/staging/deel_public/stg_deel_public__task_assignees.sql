-- stg_deel_public__task_assignees

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as task_assignee_id,

        -- IDs
        task_id,

        -- Strings
        assignee as assignee_hris_organization_user_id,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        dismissed_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_public', 'task_assignees') }}
    where _fivetran_deleted = false
)

select *
from final
