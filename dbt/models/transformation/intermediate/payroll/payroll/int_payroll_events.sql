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

stg_payroll_event_steps as (
    select
        payroll_event_id,
        user_id,
        to_state,
        created_at
    from {{ ref('stg_deel_employment__payroll_event_steps') }}
),

stg_users as (
    select
        user_id,
        email
    from {{ ref('stg_deel_public__users') }}
),

/* int_country_assignments is the model to identify all PRMs and PIMs for EOR, GP and PEO */
country_assignments as (
    select
        ca.assigned_role,
        ca.country_code,
        ap.user_id
    from {{ ref('int_country_assignments_activity') }} as ca
        left join {{ ref('stg_deel_public__admin_profile') }} as ap -- to get user IDs
            on ca.admin_profile_id = ap.admin_profile_id
    where
        ca.is_most_recent_non_deleted = true
    qualify row_number() over (partition by ca.country_assignment_id order by ca.calendar_activity_date desc) = 1
),

/* getting the full list of PRMs */
assigned_prms as (
    select distinct user_id
    from country_assignments
    where assigned_role in ('PRM', 'PRM Backup', 'PRM PEO', 'PYG PRM')
),

/* getting the full list of PIMs */
assigned_pims as (
    select distinct user_id
    from country_assignments
    where assigned_role in ('PIM', 'PIM Backup', 'PIM Team Lead')
),

/* identifying the PRMs that had action in payroll cycle */
cycle_steps_prm_users as (
    select
        pes.payroll_event_id,
        listagg(distinct u.email, ' | ') within group (order by u.email) as payroll_cycle_prm
    from stg_payroll_event_steps as pes
        inner join assigned_prms
            on pes.user_id = assigned_prms.user_id
        left join stg_users as u
            on pes.user_id = u.user_id
    group by pes.payroll_event_id
),

/* identifying the PIMs that had action in payroll cycle */
cycle_steps_pim_users as (
    select
        pes.payroll_event_id,
        listagg(distinct u.email, ' | ') within group (order by u.email) as payroll_cycle_pim
    from stg_payroll_event_steps as pes
        inner join assigned_pims
            on pes.user_id = assigned_pims.user_id
        left join stg_users as u
            on pes.user_id = u.user_id
    group by pes.payroll_event_id
),

/* getting the last payroll step */
last_payroll_event_state as (
    select
        payroll_event_id,
        to_state as payroll_last_step_state
    from stg_payroll_event_steps
    qualify row_number() over (partition by payroll_event_id order by created_at desc) = 1
),

final as (
    select
        -- IDs
        pe.payroll_event_id,
        pe.payroll_settings_id,
        pe.payroll_schedule_id,
        pe.payroll_calendar_id,
        ps.payroll_legal_entity_id,
        le.organization_id as payroll_organization_id,
        ps.icp_id,
        pe.global_ledger_log_id,

        -- Strings
        gl.gl_report_id_list,
        le.name as payroll_legal_entity_name,
        le.country_code as payroll_legal_entity_country_code,
        iff(ps.experience_type = 'EOR', 'DEEL', coalesce(pe.payroll_payment_method, le.payment_method)) as payroll_payment_method,
        pe.payroll_cycle_reference,
        pe.state as cycle_state,
        pe.action_state as cycle_action_state,
        last_step_state.payroll_last_step_state,
        ps.cycle_type,
        pe.payroll_event_type,
        ps.experience_type,
        cycle_steps_prm_users.payroll_cycle_prm,
        cycle_steps_pim_users.payroll_cycle_pim,
        pe.metadata:centralBankFxRate.destinationCurrency::string as fx_destination_currency,
        pe.metadata:centralBankFxRate.sourceCurrency::string as fx_source_currency,
        pe.metadata['offCycleType']::string as off_cycle_type,

        -- Numerics
        pe.payroll_current_version,
        to_number(pe.metadata:centralBankFxRate.rate::string, 12, 4) as fx_rate,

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
        pe.metadata:centralBankFxRate.date::date as fx_conversion_date,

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
        left join cycle_steps_prm_users
            on pe.payroll_event_id = cycle_steps_prm_users.payroll_event_id
        left join cycle_steps_pim_users
            on pe.payroll_event_id = cycle_steps_pim_users.payroll_event_id
        left join last_payroll_event_state as last_step_state
            on pe.payroll_event_id = last_step_state.payroll_event_id
)

select *
from final
