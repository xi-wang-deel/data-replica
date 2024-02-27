-- int_payroll_events

{{
  config(
    materialized = 'table',
    unique_key = 'payroll_event_id',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with payroll_events as (
    select *
    from {{ ref('stg_deel_employment__payroll_events') }}
),

payroll_settings as (
    select *
    from {{ ref('stg_deel_employment__payroll_settings') }}
),

final as (
    select
        -- IDs
        pe.payroll_event_id,
        pe.payroll_settings_id,
        pe.payroll_schedule_id,
        pe.payroll_calendar_id,
        ps.payroll_legal_entity_id,
        ps.icp_id,
        pe.global_ledger_report_id,
        pe.global_ledger_log_id,

        -- Strings
        pe.payroll_cycle_reference,
        pe.state,
        pe.action_state,
        ps.cycle_type,
        pe.payroll_event_type,
        ps.experience_type,

        -- Numerics
        pe.payroll_current_version,

        -- Booleans
        ps.is_payroll_entity_setting_active,
        ps.is_soft_gp_enabled,
        ps.has_embedded_payroll_enabled,

        /* flag with accurate information from 16th Feb, the date when the database in the backend was created */
        pe.global_ledger_log_id is not null and pe.global_ledger_report_id is null as has_gl_generation_error,

        -- Dates
        pe.cycle_start_date,
        pe.cycle_end_date,

        -- Timestamps
        pe.cycle_lock_at,
        pe.created_at as payroll_event_created_at,
        ps.deactivated_at as payroll_setting_deactivated_at

    from payroll_events as pe
        inner join payroll_settings as ps
            on pe.payroll_settings_id = ps.payroll_settings_id
)

select *
from final
