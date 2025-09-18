-- int_deel_employment_payroll_events_joined

{{
  config(
    materialized = 'table',
    unique_key = 'employment_payroll_event_id',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        epe.employment_payroll_event_id,
        epe.payroll_event_id,
        employment.employment_id,
        employment.contract_oid,
        employment.payroll_legal_entity_id,
        employment.gp_contract_id,
        employment.client_team_id,
        employment.icp_id,
        payroll_events.payroll_settings_id,

        -- Strings
        payroll_events.payroll_cycle_reference,
        epe.employee_status,
        payroll_events.cycle_state,
        payroll_events.payroll_event_type,
        payroll_events.experience_type,
        payroll_events.cycle_action_state,

        -- Booleans
        employment.is_migrated_from_previous_payroll_provider,
        payroll_events.is_created_by_admin,

        -- Dates
        payroll_events.cycle_start_date,
        payroll_events.cycle_end_date,
        payroll_events.cycle_lock_at,
        payroll_events.cycle_closed_at,
        payroll_events.payroll_event_created_at

    from {{ ref('stg_deel_employment__employment_payroll_events') }} as epe
        inner join {{ ref('int_payroll_events') }} as payroll_events
            on epe.payroll_event_id = payroll_events.payroll_event_id
        left join {{ ref('stg_deel_employment__employments') }} as employment
            on epe.employment_id = employment.employment_id
)

select *
from final
--temp fix, discussion https://letsdeel.slack.com/archives/C06BXR86VJ7/p1758153429152429?thread_ts=1758152479.610579&cid=C06BXR86VJ7
qualify row_number() over (partition by employment_id, payroll_event_id order by 1 desc) = 1
