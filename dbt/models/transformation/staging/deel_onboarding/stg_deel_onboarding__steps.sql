-- stg_deel_onboarding__steps.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_onboarding',
    unique_key = 'step_id',
    tags = ['hourly', 'onboarding']
  )
}}

with final as (
    select
        -- IDs
        id as step_id,
        default_step_id,
        checklist_id,

        -- Strings
        custom_status_label,
        status,
        description,

        -- Numerics

        -- Booleans
        visible,
        completed_by,

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        deleted_at,
        completed_at,
        due_date,
        processing_at,
        dismissed_at,
        start_date,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_onboarding', 'steps') }}
    where
        _fivetran_deleted = false
        and
        deleted_at is null
)

select *
from final
