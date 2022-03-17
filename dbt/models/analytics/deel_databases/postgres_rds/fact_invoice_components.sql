{{ config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["transform"]
) }}

with invoice_component_due_dates as (
    select
        i.invoice_id,
        min(pc.due_at) as first_due_date,
        max(pc.due_at) as last_due_date
    from
        {{ active_snapshot('invoices_snapshot') }} i
        left join {{ active_snapshot('invoices_payment_cycles_snapshot') }} ipc
            on ipc.invoice_id = i.invoice_id
        left join {{ active_snapshot('payment_cycle_snapshot') }} pc
            on pc.payment_cycle_id = ipc.payment_cycle_id
    where coalesce(i.root_invoice_id, i.autopilot_root_invoice_id) is not null
    group by 1
),

hourly_report_pivoted as (
    select
        invoice_id,
        sum("'accrued_holiday'") as accrued_holiday,
        sum("'additional_fee'") as additional_fee,
        sum("'allowance'") as allowance,
        sum("'bonus'") as bonus,
        sum("'commission'") as commission,
        sum("'deduction'") as deduction,
        sum("'deposit'") as deposit,
        sum("'employer_cost'") as employer_cost,
        sum("'expense'") as expense,
        sum("'health_allowance'") as health_allowance,
        sum("'health_benefit'") as health_benefit,
        sum("'health_insurance_fee'") as health_insurance_fee,
        sum("'management_fee'") as management_fee,
        sum("'offcycle'") as offcycle,
        sum("'other'") as other,
        sum("'overtime'") as overtime,
        sum("'pension'") as pension,
        sum("'pro_rata'") as pro_rata,
        sum("'refund'") as refund,
        sum("'severance'") as severance,
        sum("'signing_bonus'") as signing_bonus,
        sum("'signing_bonus_employer_cost'") as signing_bonus_employer_cost,
        sum("'task'") as task,
        sum("'vat'") as vat,
        sum("'witholding_tax'") as witholding_tax,
        sum("'work'") as work_salary

    from {{ ref('fact_hourly_report') }}
         pivot ( sum(total) for type
         in ('accrued_holiday', 'additional_fee', 'allowance', 'bonus', 'commission', 'deduction', 'deposit', 'deposit_refund', 'employer_cost',
             'expense', 'health_allowance', 'health_benefit', 'health_insurance_fee', 'management_fee', 'offcycle', 'other', 'overtime', 'pension',
             'pro_rata', 'refund', 'severance', 'signing_bonus', 'signing_bonus_employer_cost', 'task', 'time_off', 'vat', 'witholding_tax', 'work'))
         as p
    group by 1
    order by invoice_id
),

deel_fees_related_contract_id as (
    select distinct
        ic.invoice_id,
        case
            when ic.contract_id in ('-208', '-207') then substring(ic.description, position('for contract', ic.description) + 13, position('for contract', ic.description) + 21)
        end as saas_fees_contract_oid,
        case
            when ic.contract_id in ('-214') then substring(ic.description, position('for contract', ic.description) + 13, position('for contract', ic.description) + 21)
        end as equipment_fees_contract_oid,
        case
            when ic.contract_id in ('-215') then substring(ic.description, position('for contract', ic.description) + 13, position('for contract', ic.description) + 21)
        end as dpa_fees_contract_oid,
        case
            when ic.contract_id in ('-221') then substring(ic.description, position('for contract', ic.description) + 13, position('for contract', ic.description) + 21)
        end as premium_fees_contract_oid,
        case
            when ic.contract_id in ('-217') then substring(ic.description, position('from Payment', ic.description) + 14, position('from Payment', ic.description) + 21)
        end as outstanding_balance_payment_id,
        coalesce(saas_fees_contract_oid, equipment_fees_contract_oid, dpa_fees_contract_oid, premium_fees_contract_oid, cs.contract_oid ) as transformed_contract_oid
    from {{ active_snapshot('invoices_snapshot') }} as ic
    left join {{ active_snapshot('contract_snapshot') }} as cs
        on cs.contract_id = ic.contract_id
    where ic.contract_id in ('-208', '-214', '-215', '-217', '-221')
)

select
    i.invoice_id,
    'https://admin.deel.network/invoices/single/' || i.invoice_id as admin_dash_link,
    i.contract_id,
    i.contractor_profile_id,
    i.profile_id as client_profile_id,

    coalesce(i.root_invoice_id, i.autopilot_root_invoice_id) as real_invoice_id,
    i.transaction_id,
    i.contractor_tx_id,
    i.team_id,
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
    case
        when i.currency_rates is null
        then null
        else coalesce(i.currency_rates['rates'][i.currency],1)::numeric(38,8)
    end as fx_rate,
    case
        when i.currency_rates is null
        then null
        else i.amount / coalesce(i.currency_rates['rates'][i.currency],1)::numeric(38,8)
    end as amount_usd,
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

    i.currency_rates,
    i.payment_fees,
    i.exchange_fees,
    i.fx_fees_params,
    i.created_at,
    i.updated_at,

    -- invoice can have multiple payment cycles
    -- when payment cycle goes overdue we get the same invoice, and generate a new payment cycle
    icdd.first_due_date,
    icdd.last_due_date,

    -- custom fields
    case
        when i.updated_at is null then null
        when date_part('day', i.updated_at) >= 25 then true
        when date_part('day', i.updated_at) < 25 then false
    end as invoice_updated_after_25th,
    case
        when datediff('day', i.created_at,current_date()) > 30 then ' 30 days +'
        else to_char(i.created_at, 'yyyy-mm-dd')
    end as created_date_category, --Column for back-office cleanliness dashboard

    --hourly_report_pivoted fields for finance csv tables
    hrp.accrued_holiday,
    hrp.additional_fee,
    hrp.allowance,
    hrp.bonus,
    hrp.commission,
    hrp.deduction,
    hrp.deposit,
    hrp.employer_cost,
    hrp.expense,
    hrp.health_allowance,
    hrp.health_benefit,
    hrp.health_insurance_fee,
    hrp.management_fee,
    hrp.offcycle,
    hrp.other,
    hrp.overtime,
    hrp.pension,
    hrp.pro_rata,
    hrp.refund,
    hrp.severance,
    hrp.signing_bonus,
    hrp.signing_bonus_employer_cost,
    hrp.task,
    hrp.vat,
    hrp.witholding_tax,
    hrp.work_salary,

    --custom_hourly-report fields
    round((hrp.management_fee / coalesce(i.currency_rates['rates'][i.currency],1)::numeric(38,8)),2) as management_fee_usd,

    --custom_contract_oid fields from Deel Fees -- ic.contract_id in ('-208', '-214', '-215', '-217', '-221')
    rci.transformed_contract_oid,
    rci.outstanding_balance_payment_id,
    coalesce(cs.contractor_profile_id, i.contractor_profile_id) as transformed_contractor_profile_id,
    coalesce(cs.client_profile_id, i.profile_id) as transformed_client_profile_id,

    --custom fields for receivables report
    case when i.status in ('pending', 'open') and datediff(hour, icdd.first_due_date, current_date()) / 24 <= 0 then 'current'
         when i.status in ('pending', 'open') and datediff(hour, icdd.first_due_date, current_date()) / 24 between 0 and 30 then '0 - 30 days'
         when i.status in ('pending', 'open') and datediff(hour, icdd.first_due_date, current_date()) / 24 between 30 and 60 then '31 - 60 days'
         when i.status in ('pending', 'open') and datediff(hour, icdd.first_due_date, current_date()) / 24 between 60 and 90 then '61 - 90 days'
         when i.status in ('pending', 'open') and datediff(hour, icdd.first_due_date, current_date()) / 24 > 90 then '90+ days'
    end as current_overdue_category


from
    {{ active_snapshot('invoices_snapshot') }} i
    left join invoice_component_due_dates icdd
        on icdd.invoice_id = i.invoice_id
    left join hourly_report_pivoted as hrp
        on hrp.invoice_id = i.invoice_id
    left join deel_fees_related_contract_id as rci
        on rci.invoice_id = i.invoice_id
    left join {{ ref('fact_contracts') }} as cs
        on cs.contract_oid = rci.transformed_contract_oid
where
    coalesce(i.root_invoice_id, i.autopilot_root_invoice_id) is not null

