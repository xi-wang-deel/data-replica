-- int_gp_employment_payroll_events_joined.sql

{{
  config(
    materialized = 'table',
    unique_key = 'employment_payroll_event_id',
    schema = 'payroll',
    tags = ['hourly'],
    enabled = false
  )
}}

-- employment only gp as ssot --> deprecate

with gp_employment as (
    select employment.*
    from {{ ref('stg_deel_employment__employments') }} as employment
        left join {{ ref('int_contracts') }} as contracts
            on employment.contract_oid = contracts.contract_oid
    where contracts.contract_type_main = 'gp'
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
        gp_employment.employment_id,
        gp_employment.contract_oid,
        gp_employment.payroll_legal_entity_id,
--         gp_employment.gp_contract_id,
        gp_employment.client_team_id,
        gp_employment.icp_id,
        payroll_events.payroll_settings_id,

        -- Strings
        employment_payroll_events.employee_status,
        payroll_events.state as payroll_event_state,
        gp_employment.employee_number,

        -- Booleans
        gp_employment.is_migrated_from_previous_payroll_provider,
        coalesce(row_number() over (partition by gp_employment.employment_id order by payroll_events.cycle_start_date asc) = 1, false)
            as is_first_cycle,

        -- Dates
        payroll_events.cycle_start_date,
        payroll_events.cycle_end_date

    from gp_employment
        left join employment_payroll_events
            on gp_employment.employment_id = employment_payroll_events.employment_id
        left join payroll_events
            on employment_payroll_events.payroll_event_id = payroll_events.payroll_event_id
)

select *
from final
