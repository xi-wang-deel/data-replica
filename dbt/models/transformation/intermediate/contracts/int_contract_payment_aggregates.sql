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
        contract_type,
        contract_type_main
    from {{ ref('stg_deel_public__contract') }}
),

/*
    Payment related fields for EOR and IC come from invoice database
 */
invoices as (
    select
        contract_id,
        invoice_id,
        is_parent_invoice,
        created_at,
        paid_at,
        is_paid
    from {{ ref('int_child_invoices') }}
    union all
    select
        contract_id,
        invoice_id,
        is_parent_invoice,
        created_at,
        paid_at,
        is_paid
    from {{ ref('int_payment_statements') }}
    union all
    select
        contract_id,
        invoice_id,
        is_parent_invoice,
        created_at,
        paid_at,
        is_paid
    from {{ ref('int_credit_notes') }}
    union all
    select
        contract_id,
        invoice_id,
        is_parent_invoice,
        created_at,
        paid_at,
        is_paid
    from {{ ref('int_refund_statements') }}
),

/*
    Getting the invoice ID not deleted for the payment cycles (EOR and IC)
    Inner join is used to remove deleted invoices for payment cycle since one payment cycle could have more than one invoice id
 */
invoice_payment_cycles as (
    select
        ipc.payment_cycle_id,
        ipc.invoice_id
    from {{ ref('stg_deel_public__invoices_payment_cycles') }} as ipc
        inner join invoices as i
            on ipc.invoice_id = i.invoice_id
),

/*
    All payment cycles, except off cycles, for EOR and IC, even the cycles without payment (old payment cycles)
 */

payment_cycles as (
    select
        pc.payment_cycle_id,
        ipc.invoice_id,
        pc.contract_id,
        pc.created_at,
        pc.due_at,
        pc.status as payment_cycle_status,
        pc.start_at as payment_cycle_start_at,
        pc.end_at as payment_cycle_end_at,
        false as is_offcycle
    from {{ ref('stg_deel_public__payment_cycle') }} as pc
        left join invoice_payment_cycles as ipc
            on pc.payment_cycle_id = ipc.payment_cycle_id
),

/*
    Getting all off payment cycle for EOR and IC, except the deleted records
 */

payment_off_cycles as (
    select
        eor_off_cycle_id as payment_cycle_id,
        invoice_id,
        contract_id,
        created_at::timestamp_ntz as created_at,
        due as due_at,
        status as payment_cycle_status,
        created_at as payment_cycle_start_at,
        created_at as payment_cycle_end_at,
        true as is_offcycle
    from {{ ref('stg_deel_public__off_cycles') }}
    where deleted_at is null
),

/*
    Union "regular" payment cycle with payment off cycle to get all payment cycles for EOR and IC
 */
payment_cycle_union_off_cycle as (
    select *
    from payment_cycles
    union all
    select *
    from payment_off_cycles
),

eor_ic_cycles as (
    select
        *,
        row_number() over (partition by contract_id, payment_cycle_start_at order by created_at desc, invoice_id desc, payment_cycle_id desc) as contract_cycle_order_desc, --to exclude duplicated cycles
        lead(due_at, 1) over (partition by contract_id order by payment_cycle_start_at, payment_cycle_id, invoice_id) as next_payment_due_at
    from payment_cycle_union_off_cycle
),

/*
    Payroll cycle for GP and PEO.
    EOR have payroll cycle too but it was excluded from query because EOR data is coming from payment cycle
 */
payroll_cycle as (
    select
        pej.contract_oid,
        pej.payroll_event_id,
        pej.cycle_start_date as payroll_cycle_start_date,
        pej.cycle_end_date as payroll_cycle_end_date,
        pej.payroll_event_type = 'OFFCYCLE' as is_offcycle,
        lead(csm.expected_pay_date, 1)
            over (partition by pej.contract_oid order by pej.cycle_start_date, pej.cycle_end_date, pej.employment_payroll_event_id)
            as next_payment_due_at
    from {{ ref('int_deel_employment_payroll_events_joined') }} as pej
        left join {{ ref('int_payroll_calendar_steps_mapped') }} as csm
            on pej.payroll_event_id = csm.payroll_event_id
        left join contracts
            on pej.contract_oid = contracts.contract_oid
    where contracts.contract_type_main != 'eor'
),

/*
    Payment related fields for GP when Deel are responsible for employee payment comes from payment request database
    PEO payment related fields are missing for now. The postgres table don't have payment status COMPLETED to get the date
    GP workers where client is responsible for payment is missing too
 */
payment_requests as (
    select
        pr.beneficiary_id as contract_oid,
        pr.payroll_event_id,
        pr.payroll_cycle_start,
        pr.amount_usd,
        pr.request_created_at,
        pr.request_completed_at,
        pr.status
    from {{ ref('int_payment_requests') }} as pr
        left join contracts
            on pr.beneficiary_id = contracts.contract_oid
    where
        pr.purpose_code = 'SALARY'
        and pr.status = 'COMPLETED'
        and pr.request_deleted_at is null
        and contracts.contract_type_main != 'eor'
        and pr.payroll_event_id is not null
    /* some contracts have two valid payment request record, example contract_oid mgjd6kq */
    qualify row_number() over (partition by pr.beneficiary_id, pr.payroll_event_id order by pr.request_created_at desc) = 1
),

/*
    Getting aggregated payment fields for GP contracts when Deel owns the responsibility to pay the employee
 */

payment_request_aggregated as (
    select
        pr.contract_oid,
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
    from payment_requests as pr
    group by 1
),

hourly_report as (
    select
        payment_cycle_id,
        contract_id,
        reported_at,
        status,
        type,
        total_usd,
        row_number()
            over (partition by contract_id order by created_at desc, reported_at desc, total_usd desc, hourly_report_id desc)
            as hourly_report_order_desc
    from {{ ref('int_hourly_report') }}
    where deleted_at is null
),

/*
    Getting aggregated fields from hourly report for EOR and IC contracts
 */

hourly_report_payments_aggregated as (
    select
        contract_id,
        round(
            sum(
                iff(
                    reported_at >= add_months(date_trunc('month', current_date()), -1) and reported_at < date_trunc('month', current_date()),
                    total_usd,
                    0
                )
            ),
            2
        ) as paid_work_last_complete_month_amount_usd
    from hourly_report
    where status = 'paid'
    group by 1
),

/*
    Getting aggregated fields from invoice database for EOR and IC contracts
 */

invoices_aggregated as (
    select
        contract_id,
        min(paid_at) as first_payment_at,
        max(paid_at) as last_payment_at
    from invoices
    where is_paid = true
    group by 1
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['c.contract_id',
                            'eor_ic_cycles.payment_cycle_id',
                            'payroll.payroll_event_id'
                            ]
        ) }} as unique_key,
        c.contract_id,
        c.contract_oid,
        eor_ic_cycles.payment_cycle_id, --ID for EOR and IC cycles
        payroll.payroll_event_id, --ID for GP and PEO cycles

        -- Strings
        c.contract_type,
        c.contract_type_main,
        coalesce(eor_ic_cycles.payment_cycle_status, pr.status) as payment_cycle_status,
        case
            /* some payment requests (for GP and PEO) and invoices (for EOR and IC) are created but not paid */
            when coalesce(pr.request_completed_at, i.paid_at) is null then 'not paid'
            when coalesce(pr.request_completed_at, i.paid_at) = coalesce(ia.first_payment_at, pra.first_payment_at) then 'new'
            else 'renewal'
        end as new_or_renewal_payment,

        -- Numerics
        coalesce(pra.paid_work_last_complete_month_amount_usd, hrp.paid_work_last_complete_month_amount_usd, 0)
            as paid_work_last_complete_month_amount_usd,
        hourly_report.type as latest_hourly_report_type,
        hourly_report.status as latest_hourly_report_status,

        -- Booleans
        /*  100% null for GP and PEO;
            part of records are null for IC and EOR (cycles without invoice)
         */
        i.is_parent_invoice,
        coalesce(eor_ic_cycles.is_offcycle, payroll.is_offcycle) as is_offcycle,

        -- Dates

        -- Timestamps
        coalesce(i.paid_at, pr.request_completed_at) as paid_at,
        coalesce(eor_ic_cycles.next_payment_due_at, payroll.next_payment_due_at) as next_payment_due_at,
        coalesce(eor_ic_cycles.payment_cycle_start_at::date, payroll.payroll_cycle_start_date) as cycle_start_date,
        coalesce(eor_ic_cycles.payment_cycle_end_at::date, payroll.payroll_cycle_end_date) as cycle_end_date,
        coalesce(ia.first_payment_at, pra.first_payment_at) as first_payment_at,
        coalesce(ia.last_payment_at, pra.last_payment_at) as last_payment_at,
        hourly_report.reported_at as latest_hourly_report_reported_at

    from contracts as c
        /* HISTORICAL JOINS */
        left join hourly_report as hourly_report
            on c.contract_id = hourly_report.contract_id
            /* getting latest dimensions for hourly report for each contract */
            and hourly_report.hourly_report_order_desc = 1
        left join eor_ic_cycles
            on c.contract_id = eor_ic_cycles.contract_id
            /* some payment cycle are duplicated. getting the most recent based in created_at field */
            and eor_ic_cycles.contract_cycle_order_desc = 1
        left join invoices as i
            on eor_ic_cycles.invoice_id = i.invoice_id
        left join payroll_cycle as payroll
            on c.contract_oid = payroll.contract_oid
        left join payment_requests as pr
            on
                payroll.contract_oid = pr.contract_oid
                and payroll.payroll_event_id = pr.payroll_event_id
        /* AGGREGATED JOINS */
        left join payment_request_aggregated as pra
            on c.contract_oid = pra.contract_oid
        left join hourly_report_payments_aggregated as hrp
            on c.contract_id = hrp.contract_id
        left join invoices_aggregated as ia
            on c.contract_id = ia.contract_id
)

select *
from final
