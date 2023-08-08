-- int_deel_employment_payroll_events_joined.sql

{{
  config(
    materialized = 'table',
    unique_key = 'employment_payroll_event_id',
    schema = 'deel_employment',
    tags = ['hourly']
  )
}}

with employment as (
    select *
    from {{ ref('stg_deel_employment__employments') }}
),

employment_payroll_events as (
    select *
    from {{ ref('stg_deel_employment__employment_payroll_events') }}
),

payroll_events as (
    select *
    from {{ ref('stg_deel_employment__payroll_events') }}
),

final as (
    select
        -- IDs
        employment_payroll_events.employment_payroll_event_id,
        employment_payroll_events.payroll_event_id,
        employment.employment_id,
        employment.contract_oid,
        employment.payroll_legal_entity_id,
        employment.gp_contract_id,
        employment.client_team_id,
        employment.icp_id,
        payroll_events.payroll_settings_id,

        -- Strings
        employment_payroll_events.employee_status,
        payroll_events.state as payroll_event_state,

        -- Booleans
        employment.is_migrated_from_previous_payroll_provider,

        -- Dates
        payroll_events.cycle_start_date,
        payroll_events.cycle_end_date

    from employment_payroll_events
        left join employment
            on employment.employment_id = employment_payroll_events.employment_id
        left join payroll_events
            on employment_payroll_events.payroll_event_id = payroll_events.payroll_event_id
)

select *
from final
