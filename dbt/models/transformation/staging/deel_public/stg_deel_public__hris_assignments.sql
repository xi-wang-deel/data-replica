-- stg_deel_public__hris_assignments.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'hris_assignment_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as hris_assignment_id,
        oid as hris_assignment_oid,
        organization_id,
        hris_workflow_id,

        -- Strings
        title as assignment_title,
        description as assignment_description,
        target_page,
        target_custom_url,
        target_custom_title,
        status as assignment_status,

        -- Numerics
        created_by,

        -- Booleans
        reminder_sent,

        -- Dates

        -- Timestamps
        _fivetran_synced,
        due_date,
        created_at,
        completed_at,
        remind_at

        -- Semi-structured data

    from {{ source('deel_public', 'hris_assignments') }}
    where
        _fivetran_deleted = false
)

select *
from final
