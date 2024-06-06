-- int_contract_payment_aggregates

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly']
) }}

with contracts as (
    select
        contract_id,
        contract_oid,
        contract_type_main
    from {{ ref('stg_deel_public__contract') }}
),

payment_cycle as (
    select
        payment_cycle_id,
        contract_id,
        due_at as next_payment_due_at,
        status as payment_cycle_status,
        start_at,
        row_number() over (partition by contract_id order by created_at desc, start_at desc) as rn
    from {{ ref('stg_deel_public__payment_cycle') }}
),

payroll_cycle as (
    select
        pej.contract_oid,
        csm.expected_pay_date
    from {{ ref('int_deel_employment_payroll_events_joined') }} as pej
        left join {{ ref('int_payroll_calendar_steps_mapped') }} as csm
            on pej.payroll_event_id = csm.payroll_event_id
    where pej.payroll_event_status in ('AWAITING_SELF_PAYMENT', 'AWAITING_GP_PAYMENT')
    qualify row_number() over (partition by pej.contract_oid order by pej.cycle_start_date desc) = 1
),

hourly_report as (
    select
        payment_cycle_id,
        contract_id,
        reported_at,
        status,
        type,
        total_usd,
        deleted_at
    from {{ ref('int_hourly_report') }}
),

payment_requests as (
    select
        pr.beneficiary_id as contract_oid,
        round(
            sum(
                iff(
                    pr.payroll_cycle_start >= add_months(date_trunc('month', current_date()), -1)
                    and pr.payroll_cycle_start < date_trunc('month', current_date()),
                    pr.amount_usd,
                    0
                )
            ),
            2
        ) as paid_work_last_complete_month_amount_usd,
        min(pr.request_completed_at) as first_payment_at,
        max(pr.request_completed_at) as last_payment_at
    from {{ ref('int_payment_requests') }} as pr
        left join contracts as c
            on pr.beneficiary_id = c.contract_oid
    where
        pr.purpose_code = 'SALARY'
        and pr.status = 'COMPLETED'
        and pr.request_deleted_at is null
    group by 1
),

hourly_report_payments as (
    select
        hr.contract_id,
        round(
            sum(
                iff(
                    pc.start_at >= add_months(date_trunc('month', current_date()), -1) and pc.start_at < date_trunc('month', current_date()),
                    hr.total_usd,
                    0
                )
            ),
            2
        ) as paid_work_last_complete_month_amount_usd,
        min(hr.reported_at) as first_payment_at,
        max(hr.reported_at) as last_payment_at
    from hourly_report as hr
        left join payment_cycle as pc
            on hr.payment_cycle_id = pc.payment_cycle_id
    where
        hr.status = 'paid'
        and hr.deleted_at is null
    group by 1
),

latest_hourly_report as (
    select
        contract_id,
        max(type) as latest_hourly_report_type,
        max(status) as latest_hourly_report_status,
        max(reported_at) as latest_hourly_report_reported_at
    from hourly_report
    group by 1
),

invoices as (
    select
        contract_id,
        is_parent_invoice,
        min(paid_at) as first_payment_at,
        max(paid_at) as last_payment_at
    from {{ ref('base_invoices') }}
    where
        is_paid = true
    group by 1, 2
),


final as (
    select
        -- IDs
        c.contract_id,
        c.contract_oid,
        c.contract_type_main,

        -- Strings
        pc.payment_cycle_status,

        case
            when i.contract_id is null then 'no_payment'
            when date_trunc('month', coalesce(i.first_payment_at, pr.first_payment_at)) = date_trunc('month', current_date) then 'new'
            else 'renewal'
        end as new_or_renewal_payment,

        -- Numerics
        coalesce(pr.paid_work_last_complete_month_amount_usd, hrp.paid_work_last_complete_month_amount_usd, 0)
            as paid_work_last_complete_month_amount_usd,
        lhr.latest_hourly_report_type,
        lhr.latest_hourly_report_status,

        -- Booleans
        i.is_parent_invoice,

        -- Dates

        -- Timestamps
        coalesce(i.first_payment_at, pr.first_payment_at) as first_payment_at,
        coalesce(i.last_payment_at, pr.last_payment_at) as last_payment_at,

        coalesce(pc.next_payment_due_at, payroll.expected_pay_date) as next_payment_due_at,
        lhr.latest_hourly_report_reported_at

    from contracts as c
        left join payment_requests as pr
            on c.contract_oid = pr.contract_oid
        left join hourly_report_payments as hrp
            on c.contract_id = hrp.contract_id
        left join latest_hourly_report as lhr
            on c.contract_id = lhr.contract_id
        left join payment_cycle as pc
            on
                c.contract_id = pc.contract_id
                and pc.rn = 1
        left join invoices as i
            on c.contract_id = i.contract_id
        left join payroll_cycle as payroll
            on c.contract_oid = payroll.contract_oid
)

select *
from final
