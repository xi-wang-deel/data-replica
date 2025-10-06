-- eor_offcycle_payroll_requests.sql

{{
  config(
    materialized = 'table',
    unique_key = 'on_demand_payroll_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with offcycle_payroll_events as (
    select *
    from {{ ref('int_payroll_events') }}
    where
        payroll_event_type = 'OFFCYCLE'
        and experience_type = 'EOR'
),

anytime_payroll_fees as (
    select
        hourly_report_id,
        invoice_id,
        type,
        total_usd as anytime_payroll_fee_usd
    from {{ ref('int_hourly_report') }}
    where type = 'anytime_payroll_fee'
    qualify row_number() over (partition by invoice_id, type order by created_at desc) = 1
    --temporarily fix, payroll team is addressing this one
    --https://letsdeel.slack.com/archives/C08CRSE8JAW/p1739279281098519
),

payment_request as (
    select *
    from {{ ref('int_payment_requests') }}
),

termination_end_date as (
    select
        eor_contract_id,
        end_date,
        status,
        created_at
    from {{ ref('stg_deel_eor_experience__termination_flows') }}
    where status != 'CANCELLED'
),

payout_requests as (
    select * from {{ ref('int_payout_requests_enriched') }}
    where payout_request_deleted_at is null
    qualify row_number() over (partition by payroll_event_id, contract_oid order by first_request_created_at desc) = 1
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['odp.on_demand_payroll_id', 'payment_request.request_id']) }} as unique_key,
        odp.on_demand_payroll_id,
        odp.eor_contract_id,
        odp.contract_oid,
        odp.invoice_id,
        odp.submitted_by_profile_id,
        odp.payroll_event_id,
        payment_request.request_id as payment_request_id,

        -- Strings
        odp.status as request_status,
        odp.employment_country,
        odp.initiated_by as one_off_payment_initiated_by,
        offcycle_payroll_events.cycle_state as payroll_event_state,
        payment_request.status as payment_request_status,
        offcycle_payroll_events.off_cycle_type,

        -- Numerics
        anytime_payroll_fees.anytime_payroll_fee_usd,
        odp.odp_payroll_processing_sla,
        odp.odp_payment_processing_sla,
        odp.odp_payment_settlement_sla,
        odp.odp_total_buffer,
        iff(
            offcycle_payroll_events.cycle_closed_at is null,
            {{ datediff_hours_excluding_weekends('odp.submitted_at', 'current_timestamp()') }},
            {{ datediff_hours_excluding_weekends('odp.submitted_at', 'offcycle_payroll_events.cycle_closed_at') }}
        ) as hours_open_prm,
        iff(
            payment_request.request_completed_at is null,
            {{ datediff_hours_excluding_weekends('odp.submitted_at', 'current_timestamp()') }},
            {{ datediff_hours_excluding_weekends('odp.submitted_at', 'payment_request.request_completed_at') }}
        ) as hours_open_total,
        iff(
            payment_request.request_created_at is not null and payment_request.request_completed_at is null,
            {{ datediff_hours_excluding_weekends('payment_request.request_created_at', 'current_timestamp()') }},
            {{ datediff_hours_excluding_weekends('payment_request.request_created_at', 'payment_request.request_completed_at') }}
        ) as hours_open_payment,
        {{ datediff_hours_excluding_weekends('odp.created_at', 'pr.first_request_created_at') }} as hours_payroll_processing,

        -- Booleans
        odp.is_active,
        offcycle_payroll_events.cycle_state = 'CLOSED' as is_payroll_cycle_closed,
        payment_request.request_completed_at is not null as is_payment_completed,
        coalesce(
            date_trunc(day, odp.created_at) between date_trunc(day, ted.created_at) and date_trunc(day, dateadd(day, 60, ted.end_date))
            ,
            false
        ) as is_ongoing_termination,
        coalesce(ted.status = 'COMPLETED', false) as contract_termination_completed,

        -- Dates

        -- Timestamps
        odp.estimated_payday_at,
        odp.submitted_at,
        odp.created_at,
        odp.updated_at,
        odp.deel_reviewed_at,
        offcycle_payroll_events.cycle_closed_at,
        payment_request.request_created_at as payment_created_at,
        payment_request.request_completed_at as payment_completed_at,
        odp.last_payout_request_deleted_at,
        ted.created_at as termination_requested_at,
        ted.end_date::timestamp_ntz as termination_completed_end_date,
        pr.first_request_created_at

    from {{ ref('int_on_demand_payroll') }} as odp
        left join offcycle_payroll_events
            on odp.payroll_event_id = offcycle_payroll_events.payroll_event_id
        left join anytime_payroll_fees
            on odp.invoice_id = anytime_payroll_fees.invoice_id
        left join payment_request
            on
                odp.contract_oid = payment_request.beneficiary_id
                and odp.payroll_event_id = payment_request.payroll_event_id
        left join termination_end_date as ted
            on odp.eor_contract_id = ted.eor_contract_id
        left join payout_requests as pr
            on
                odp.payroll_event_id = pr.payroll_event_id
                and odp.contract_oid = pr.contract_oid
)

select *
from final
