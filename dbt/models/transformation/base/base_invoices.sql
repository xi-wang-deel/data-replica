{{ config(
    materialized = "table",
    schema = "base",
    tags = ["hourly", "transform"]
) }}

with conversion as (
    select
        fxt.conversion_date::date as conversion_date,
        fxt.to_currency,
        avg(fxt.rate) as rate
    from {{ ref('forex') }} fxt
    group by 1, 2
),

-- Parent invoices

invoice_root_ids as (
    -- child invoices
    select
        i.root_invoice_id as parent_invoice_id,
        i.invoice_id
    from {{ active_snapshot('invoices_snapshot') }} i
    where i.root_invoice_id is not null
    union all
    -- get parent id as root_invoice_id incase it has an associated payment_cycle
    select
        i.invoice_id as parent_invoice_id,
        i.invoice_id
    from {{ active_snapshot('invoices_snapshot') }} i
    where i.root_invoice_id is null
),

parent_invoice_due_dates as (
    select
        i.parent_invoice_id,
        min(coalesce(pc.due_at, oc.due)) as first_due_date,
        max(pc.due_at) as last_due_date
    from
        invoice_root_ids i
        left join {{ active_snapshot('invoices_payment_cycles_snapshot') }} ipc
            on ipc.invoice_id = i.invoice_id
        left join {{ active_snapshot('payment_cycle_snapshot') }} pc
            on pc.payment_cycle_id = ipc.payment_cycle_id
        left join {{ active_snapshot('eor_off_cycles_snapshot') }} oc
            on oc.invoice_id = i.invoice_id
    group by 1
),

-- Child invoices

child_invoice_due_dates as (
    select
        i.invoice_id,
        min(coalesce(pc.due_at, oc.due)) as first_due_date,
        max(pc.due_at) as last_due_date
    from
        {{ active_snapshot('invoices_snapshot') }} i
        left join {{ active_snapshot('invoices_payment_cycles_snapshot') }} ipc
            on ipc.invoice_id = i.invoice_id
        left join {{ active_snapshot('payment_cycle_snapshot') }} pc
            on pc.payment_cycle_id = ipc.payment_cycle_id
        left join {{ active_snapshot('eor_off_cycles_snapshot') }} oc
            on oc.invoice_id = i.invoice_id
    where i.root_invoice_id is not null
    group by 1
),

parent_paid_invoice_number_per_client as (
select
    i.invoice_id,
    count(case when i.status = 'paid' then 1 end) over(partition by i.profile_id) as number_of_paid_parent_invoice_per_client,
    min(i.paid_at) over(partition by i.profile_id) as first_paid_date_per_client
from {{ active_snapshot('invoices_snapshot') }} i
where i.root_invoice_id is null
    and i.deleted_at is null
),

earliest_processing_status as (
    -- this CTE checks the snapshot for invoices to show the first record for an invoice in the processing status
    select
        profile_id,
        invoice_id,
        status,
        updated_at
    from {{ ref('invoices_snapshot') }}
    where status = 'processing'
        and deleted_at is null
        and _fivetran_deleted = false
    qualify ifnull(lag(status) over (partition by invoice_id order by dbt_valid_from), '') != status
    order by 2,1
),

earliest_profile_compliance_review_approved as (
    -- this CTE checks the snapshot for invoices to show the first record for an invoice in the processing status
    select
        profile_id,
        is_compliance_review_confirmed,
        updated_at
    from {{ ref('profile_snapshot') }}
    where is_compliance_review_confirmed = true
        and deleted_at is null
        and _fivetran_deleted = false
    qualify row_number() over (partition by profile_id order by dbt_valid_from) = 1
    order by 2,1
),

-- Flags indicating currency change or amount change higher than 50%

sum_work_invoices as (
        select
        i.invoice_id,
        i.contract_id,
        i.currency as invoice_currency,
        i.status as invoice_status,
        i.issued_at,
        i.paid_at,
        sum(hr.total) as invoice_work_amount
    from
         {{ active_snapshot('invoices_snapshot') }} i
            join {{ active_snapshot('hourly_report_snapshot') }} hr
            on i.invoice_id = hr.invoice_id and hr.type = 'work' and hr.total > 0
    where i.invoice_id > 0
    group by 1, 2, 3, 4, 5, 6

),

previous_invoices as (
    select
        i.invoice_id,
        i.contract_id,
        i.invoice_work_amount,
        i.invoice_currency,
        i.invoice_status,
        i.issued_at,
        i.paid_at,
        lag(i.invoice_work_amount) over(partition by i.contract_id order by i.issued_at) as previous_invoice_work_amount,
        lag(i.invoice_currency) over(partition by i.contract_id order by i.issued_at) as previous_invoice_currency,
        lag(i.invoice_status) over(partition by i.contract_id order by i.issued_at) as previous_invoice_status,
        lag(i.issued_at) over(partition by i.contract_id order by i.issued_at) as previous_issued_at
    from sum_work_invoices i
    qualify lag(i.invoice_status) over(partition by i.contract_id order by i.issued_at) = 'paid'
),

flags as (
    select
        invoice_id,
        invoice_currency != previous_invoice_currency as flag_currency_changed,
        invoice_work_amount >= previous_invoice_work_amount * 1.5 and invoice_currency = previous_invoice_currency as flag_salary_changed_over_50_pct
    from previous_invoices
)

-- Final select

select
    i.invoice_id,
    'https://admin.deel.network/invoices/single/' || i.invoice_id as admin_dash_link,
    i.contract_id,
    i.root_invoice_id as parent_invoice_id,
    iff(i.root_invoice_id is null, true, false) as is_parent_invoice,
    i.contractor_profile_id,
    i.profile_id as client_profile_id,
    i.transaction_id,
    i.contractor_tx_id,
    coalesce(i.team_id, root.team_id) as team_id, -- use the team id from the root invoice when null
    coalesce(i.organization_id, root.organization_id, t.organization_id) as organization_id, -- use the root invoice team to get org when null, use org id field when team when null
    i.eor_team_id,
    i.payment_method_id,
    i.reactivated_invoice_id,
    i.payments_transaction_id,
    i.automation_rule_id,
    i.autopay_rule_id,
    i.invoice_oid,

    i.type,
    i.status,
    i.amount,
    iff(i.currency in ('USD', 'USDC'), 1, ifnull(i.currency_rates['rates'][i.currency], c.rate))::numeric(38, 8) as conversion_rate,
    iff(i.currency in ('USD', 'USDC'), 1, ifnull(i.currency_rates['rates'][i.payment_currency], c2.rate))::numeric(38, 8) as payment_conversion_rate,
    i.amount / conversion_rate as amount_usd,
    i.payment_amount,
    i.actual_amount_paid,
    i.currency,
    i.payment_currency,
    i.exchange_fee,
    i.fee,
    i.deel_fee,
    i.payment_method_fees,
    i.payment_method,
    i.external_transaction_id,
    i.approval_required_reason,
    i.issued_at,
    i.paid_at,
    i.released_by_date,
    i.beneficiary_details,
    i.money_received_at,
    i.payment_processed_at,
    i.period_end,
    i.period_start,
    i.is_auto,
    i.is_early_paid,
    i.is_paid_to_contractor,
    i.adjustment,
    i.filename,
    i.ref,
    i.charge_back,
    i.terminate_contract_after_payment,
    i.preserve,
    i.description,
    i.cancellation_reason,
    i.cancelled_at,
    i.payment_fees,
    i.exchange_fees,
    i.currency_rates,
    i.fx_fees_params,
    i.created_at,
    i.updated_at,
    i.refund_for,
    f.flag_currency_changed,
    f.flag_salary_changed_over_50_pct,

    -- invoice can have multiple payment cycles
    -- when payment cycle goes overdue we get the same invoice, and generate a new payment cycle
    coalesce(pidd.first_due_date, cidd.first_due_date) as first_due_date,
    coalesce(pidd.last_due_date, cidd.last_due_date) as last_due_date,
    iff(pinpc.number_of_paid_parent_invoice_per_client = 0 or (pinpc.number_of_paid_parent_invoice_per_client = 1 and i.status = 'paid'), true, false) as is_first_time_parent_invoice_per_client,
    iff(pinpc.number_of_paid_parent_invoice_per_client = 0 or (pinpc.number_of_paid_parent_invoice_per_client = 1 and i.status = 'paid') or i.paid_at = pinpc.first_paid_date_per_client or i.cancelled_at < pinpc.first_paid_date_per_client or i.updated_at < pinpc.first_paid_date_per_client, true, false) as was_ever_first_time_parent_invoice_per_client,
    eps.updated_at as first_processing_at_status,
    ecra.updated_at as first_client_compliance_review_approved_at
from
    {{ active_snapshot('invoices_snapshot') }} i
    left join {{ active_snapshot('invoices_snapshot') }} root
        on i.root_invoice_id = root.invoice_id
    left join {{ ref('base_team') }} t
        on i.team_id = ifnull(t.team_id, root.team_id)
    left join conversion as c
        on i.currency = c.to_currency
        and coalesce(i.paid_at::date, current_date()) = c.conversion_date
    left join conversion as c2
        on i.payment_currency = c2.to_currency
        and coalesce(i.paid_at::date, current_date()) = c2.conversion_date
    -- Due dates
    left join parent_invoice_due_dates pidd
        on pidd.parent_invoice_id = i.invoice_id
    left join child_invoice_due_dates cidd
        on cidd.invoice_id = i.invoice_id
    left join parent_paid_invoice_number_per_client pinpc
        on pinpc.invoice_id = i.invoice_id
    left join flags f
        on f.invoice_id = i.invoice_id
    left join earliest_processing_status eps
        on i.invoice_id = eps.invoice_id
    left join earliest_profile_compliance_review_approved ecra
        on i.profile_id = ecra.profile_id