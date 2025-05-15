-- stg_deel_employments_stream__payroll_events

{{
  config(
    materialized = 'view',
    schema = 'deel_employments_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select

        -- IDs
        id as payroll_event_id,
        payroll_settings_id,
        reference as payroll_cycle_reference,
        payroll_schedule_id,
        payroll_calendar_id,
        global_ledger_log_id,

        -- Strings
        state,
        action_state,
        type as payroll_event_type,
        payment_method as payroll_payment_method,

        -- Numerics
        current_version as payroll_current_version,

        -- Booleans
        is_created_by_admin,

        -- Dates
        "start" as cycle_start_date,
        end as cycle_end_date,


        -- timestamps
        lock as cycle_lock_at,
        created_at,
        updated_at,

        -- Semi-structured data
        metadata -- to be transformed downstream

    from {{ source('deel_employment_stream', 'payroll_events') }}
    where "_meta/op" != 'd'
)

select *
from final
