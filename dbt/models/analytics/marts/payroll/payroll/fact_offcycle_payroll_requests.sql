-- fact_offcycle_payroll_requests.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
) }}

with payroll_events as (
    select *
    from {{ ref('int_deel_employment_payroll_events_joined') }}
    where payroll_event_type = 'OFFCYCLE'
),

payment_request as (
    select *
    from {{ ref('int_payment_requests') }}
),

payroll_event_steps as (
    select
        payroll_event_id,
        last_payroll_submitted_at as report_submitted_at,
        last_payroll_published_at as published_at,
        last_payroll_approved_at as approved_at
    from {{ ref('int_payroll_event_steps_mapped') }}
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['payroll_events.employment_payroll_event_id', 'payment_request.request_id']) }} as unique_key,
        payroll_events.employment_payroll_event_id,
        payroll_events.payroll_event_id,
        payroll_events.employment_id,
        payroll_events.contract_oid,
        payroll_events.payroll_legal_entity_id,
        payroll_events.gp_contract_id,
        payroll_events.client_team_id,
        payroll_events.icp_id,
        payment_request.request_id as payment_request_id,

        -- Strings
        payroll_events.experience_type,
        payroll_events.payroll_cycle_reference,
        payroll_events.employee_status,
        payroll_events.cycle_state,
        payment_request.status as payment_request_status,
        payroll_events.cycle_action_state,

        -- Numerics
        iff(
            pes.published_at is null,
            {{ datediff_hours_excluding_weekends('pes.report_submitted_at', 'current_timestamp()') }},
            {{ datediff_hours_excluding_weekends('pes.report_submitted_at', 'pes.published_at') }}
        ) as hours_open_prm_calculation,
        iff(
            pes.approved_at is null,
            {{ datediff_hours_excluding_weekends('pes.published_at', 'current_timestamp()') }},
            {{ datediff_hours_excluding_weekends('pes.published_at', 'pes.approved_at') }}
        ) as hours_open_prm_processing,

        case
            when payroll_events.experience_type = 'GP'
                then
                    case
                        when payment_request.request_created_at is not null and payment_request.request_completed_at is null
                            then {{ datediff_hours_excluding_weekends('payment_request.request_created_at', 'current_timestamp()') }}
                        else {{ datediff_hours_excluding_weekends('payment_request.request_created_at', 'payment_request.request_completed_at') }}
                    end
            else {{ datediff_hours_excluding_weekends('payment_request.request_created_at', 'payroll_events.cycle_closed_at') }}
        end as hours_open_payment,

        case
            when payroll_events.experience_type = 'GP'
                then
                    case
                        when payment_request.request_completed_at is null
                            then {{ datediff_hours_excluding_weekends('pes.report_submitted_at', 'current_timestamp()') }}
                        else {{ datediff_hours_excluding_weekends('pes.report_submitted_at', 'payment_request.request_completed_at') }}
                    end
            else {{ datediff_hours_excluding_weekends('pes.report_submitted_at', 'payroll_events.cycle_closed_at') }}
        end as hours_open_total,

        -- Booleans
        payroll_events.cycle_state = 'CLOSED' as is_payroll_cycle_closed,
        payment_request.request_completed_at is not null as is_payment_completed,
        payroll_events.is_created_by_admin,

        -- Dates
        payroll_events.cycle_start_date,
        payroll_events.cycle_end_date,

        -- Timestamps
        payroll_events.cycle_closed_at,
        pes.report_submitted_at,
        pes.published_at,
        pes.approved_at,
        payment_request.request_created_at as payment_created_at,
        payment_request.request_completed_at as payment_completed_at

    from payroll_events
        left join payroll_event_steps as pes
            on payroll_events.payroll_event_id = pes.payroll_event_id
        left join payment_request
            on
                payroll_events.contract_oid = payment_request.method_client_ref
                and payroll_events.cycle_start_date = payment_request.payroll_cycle_start
                and payroll_events.cycle_end_date = payment_request.payroll_cycle_end
)

select *
from final
