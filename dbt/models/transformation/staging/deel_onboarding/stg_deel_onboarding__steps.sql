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
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        deleted_at::timestamp_tz as deleted_at,
        completed_at::timestamp_tz as completed_at,
        due_date::timestamp_tz as due_date,
        processing_at::timestamp_tz as processing_at,
        dismissed_at::timestamp_tz as dismissed_at,
        start_date::timestamp_tz as start_date,
        flow_published_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_onboarding_stream', 'steps') }}
    where
        "_meta/op" != 'd'
        and
        deleted_at is null
)

select *
from final
