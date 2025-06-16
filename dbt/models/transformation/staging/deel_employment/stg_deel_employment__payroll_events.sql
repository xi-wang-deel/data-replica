-- stg_deel_employment__payroll_events.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['hourly']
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
        is_eligible_for_pts_report,

        -- Dates
        "START" as cycle_start_date,
        "END" as cycle_end_date,


        -- Timestamps
        "LOCK" as cycle_lock_at,
        created_at,
        updated_at,

        -- Semi-structured data
        metadata -- to be transformed downstream

    from {{ ref('deel_employment__payroll_events_snapshot') }}
    where
        _fivetran_deleted = false
        and dbt_valid_to is null
)

select *
from final
