-- int_payroll_events.sql

{{
  config(
    materialized = 'table',
    unique_key = 'payroll_event_id',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with general_ledger_report as (
    select
        payroll_event_id,
        listagg(global_ledger_report_id::text, ' - ') as gl_report_id_list
    from {{ ref('stg_deel_employment__global_ledger_report_payroll_events') }}
    group by payroll_event_id
),

final as (
    select
        -- IDs
        pe.payroll_event_id,
        pe.payroll_settings_id,
        pe.payroll_schedule_id,
        pe.payroll_calendar_id,
        ps.payroll_legal_entity_id,
        le.organization_id,
        ps.icp_id,
        pe.global_ledger_log_id,

        -- Strings
        gl.gl_report_id_list,
        le.name as payroll_legal_entity_name,
        le.country_code as payroll_legal_entity_country_code,
        pe.payroll_payment_method,
        pe.payroll_cycle_reference,
        pe.state as cycle_state,
        pe.action_state as cycle_action_state,
        ps.cycle_type,
        pe.payroll_event_type,
        ps.experience_type,

        -- Numerics
        pe.payroll_current_version,

        -- Booleans
        ps.is_payroll_entity_setting_active,
        ps.is_soft_gp_enabled,
        ps.has_embedded_payroll_enabled,
        pe.is_created_by_admin,

        /* flag with accurate information from 16th Feb, the date when the database in the backend was created */
        pe.global_ledger_log_id is not null and gl.gl_report_id_list is null as has_gl_generation_error,

        -- Dates
        pe.cycle_start_date,
        pe.cycle_end_date,

        -- Timestamps
        pe.cycle_lock_at,
        iff(pe.state = 'CLOSED', pe.updated_at, null) as cycle_closed_at,
        pe.created_at as payroll_event_created_at,
        ps.deactivated_at as payroll_setting_deactivated_at

    from {{ ref('stg_deel_employment__payroll_events') }} as pe
        inner join {{ ref('stg_deel_employment__payroll_settings') }} as ps
            on pe.payroll_settings_id = ps.payroll_settings_id
        left join {{ ref('stg_deel_public__legal_entities') }} as le
            on ps.payroll_legal_entity_id = le.legal_entity_id
        left join general_ledger_report as gl
            on pe.payroll_event_id = gl.payroll_event_id
)

select *
from final
