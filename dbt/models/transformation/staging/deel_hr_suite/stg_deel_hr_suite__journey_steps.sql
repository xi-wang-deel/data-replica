-- stg_deel_hr_suite__journey_steps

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
        id as journey_step_id,

        -- IDs
        draft_for_id,
        lineage_uuid,
        duplicated_from_id,
        journey_id,

        -- Strings
        title,
        due_date_interval_unit,
        repeat_due_date_reminder_in_unit,

        -- Numerics
        repeat_due_date_reminder_in_value,
        position,
        unlocks_days_after_previous_step,
        due_date_interval_value,

        -- Booleans
        should_send_notification,
        should_send_due_date_reminder,

        -- Dates

        -- Timestamps
        _fivetran_synced,
        updated_at,
        created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'journey_steps') }}
    where _fivetran_deleted = false
)

select *
from final
