{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["hourly", "transform"]
) }}

{% set hourly_report_cols = [
    'accrued_holiday', 'additional_fee', 'allowance', 'bonus', 'commission', 'deduction', 'deposit', 'deposit_refund', 'employer_cost',
    'expense', 'health_allowance', 'health_benefit', 'health_insurance_fee', 'management_fee', 'milestone', 'offcycle', 'other', 'overtime', 'pension',
    'pro_rata', 'refund', 'severance', 'shield_service', 'signing_bonus', 'signing_bonus_employer_cost', 'task', 'time_off', 'vat', 'witholding_tax', 'work'
] %}

with conversion as (
    select
        fxt.conversion_date::date as conversion_date,
        fxt.to_currency,
        avg(fxt.rate) as rate
    from {{ ref('forex') }} fxt
    group by 1, 2
),

invoice_root_ids as (
    -- child invoices
    select
        coalesce(i.root_invoice_id, i.autopilot_root_invoice_id) as root_invoice_id,
        i.invoice_id
    from {{ active_snapshot('invoices_snapshot') }} i
    where coalesce(i.root_invoice_id, i.autopilot_root_invoice_id) is not null

    union all

    -- get parent id as root_invoice_id incase it has an associated payment_cycle
    select
        i.invoice_id as root_invoice_id,
        i.invoice_id
    from {{ active_snapshot('invoices_snapshot') }} i
    where coalesce(i.root_invoice_id, i.autopilot_root_invoice_id) is null
),

invoice_real_due_dates as (
    select
        i.root_invoice_id,
        min(pc.due_at) as first_due_date,
        max(pc.due_at) as last_due_date
    from
        invoice_root_ids i
        left join {{ active_snapshot('invoices_payment_cycles_snapshot') }} ipc
            on ipc.invoice_id = i.invoice_id
        left join {{ active_snapshot('payment_cycle_snapshot') }} pc
            on pc.payment_cycle_id = ipc.payment_cycle_id
    group by 1
),

invoice_component_due_dates as (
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

hourly_pivot_cols as (
    select
        invoice_id,
        type,
        total
    from
        {{ ref('fact_hourly_report') }}
),

hourly_report_pivoted as (
    select
        invoice_id,
        {% for col in hourly_report_cols -%}
        {{ col }} {%- if col != hourly_report_cols[-1] -%}, {% endif %}
        {% endfor %}
    from
        hourly_pivot_cols
        pivot (sum(total) for type in ( '{{ "','".join(hourly_report_cols) }}' ))
        as p (invoice_id, {{ ", ".join(hourly_report_cols) }} )
    order by 1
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
    i.root_invoice_id,
    ifnull(i.root_invoice_id, i.autopilot_root_invoice_id) as real_invoice_id,
    i.contractor_profile_id,
    i.profile_id as client_profile_id,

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
    iff(i.currency = 'USD', 1, ifnull(i.currency_rates['rates'][i.currency], c.rate))::numeric(38, 8) as conversion_rate,
    iff(i.currency = 'USD', 1, ifnull(i.currency_rates['rates'][i.payment_currency], c2.rate))::numeric(38, 8) as payment_conversion_rate,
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

    -- invoice can have multiple payment cycles
    -- when payment cycle goes overdue we get the same invoice, and generate a new payment cycle
    coalesce(irdd.first_due_date, icdd.first_due_date) as first_due_date,
    coalesce(irdd.last_due_date, icdd.last_due_date) as last_due_date,

    t.amount as early_payout_fee,
    t.amount / iff(i.currency = 'USD', 1, ifnull(i.currency_rates['rates'][i.currency], c.rate))::numeric(38, 8) as early_payout_fee_usd,

    -- custom fields
    case
        when datediff('day', i.created_at, current_date()) > 30 then ' 30 days +'
        else to_char(i.created_at, 'yyyy-mm-dd')
    end as created_date_category, --Column for back-office cleanliness dashboard

    --hourly_report_pivoted fields for finance csv tables
    {% for col in hourly_report_cols -%}
    hrp.{{ col }},
    {% if col == 'pro_rata' %} ( i.amount / (i.amount + abs(hrp.{{ col }}))) as pro_rata_percentage, {% endif %}
    {% endfor %}

    --custom_hourly-report fields
    round(hrp.management_fee / iff(i.currency = 'USD', 1, ifnull(i.currency_rates['rates'][i.currency], c.rate))::numeric(38, 8), 2) as management_fee_usd,

    --custom_contract_oid fields from Deel Fees -- ic.contract_id in ('-208', '-214', '-215', '-217', '-221')
    rci.transformed_contract_oid,
    rci.outstanding_balance_payment_id,

    --custom fields for receivables report
    case when i.status in ('pending', 'open') and datediff(hour, icdd.first_due_date, current_date()) / 24 <= 0 then '1) current'
         when i.status in ('pending', 'open') and datediff(hour, icdd.first_due_date, current_date()) / 24 between 0 and 10 then '2) overdue 0 - 10 days'
         when i.status in ('pending', 'open') and datediff(hour, icdd.first_due_date, current_date()) / 24 between 10 and 20 then '3) overdue 11 - 20 days'
         when i.status in ('pending', 'open') and datediff(hour, icdd.first_due_date, current_date()) / 24 between 20 and 30 then '4) overdue 21 - 30 days'
         when i.status in ('pending', 'open') and datediff(hour, icdd.first_due_date, current_date()) / 24 between 30 and 60 then '5) overdue 31 - 60 days'
         when i.status in ('pending', 'open') and datediff(hour, icdd.first_due_date, current_date()) / 24 between 60 and 90 then '6) overdue 61 - 90 days'
         when i.status in ('pending', 'open') and datediff(hour, icdd.first_due_date, current_date()) / 24 > 90 then '7) overdue 90+ days'
    end as current_overdue_category

from
    {{ active_snapshot('invoices_snapshot') }} i
    left join invoice_real_due_dates irdd
        on irdd.root_invoice_id = i.invoice_id
    left join invoice_component_due_dates icdd
        on icdd.invoice_id = i.invoice_id
    left join conversion as c
        on i.currency = c.to_currency
        and coalesce(i.paid_at::date, current_date()) = c.conversion_date
    left join conversion as c2
        on i.payment_currency = c2.to_currency
        and coalesce(i.paid_at::date, current_date()) = c2.conversion_date
    left join hourly_report_pivoted as hrp
        on hrp.invoice_id = i.invoice_id
    left join deel_fees_related_contract_id as rci
        on rci.invoice_id = i.invoice_id
    left join {{ active_snapshot('transactions_snapshot') }} t
        on t.invoice_id = i.invoice_id
        and t.contract_id = -204 -- early payout
        and t.transaction_type = 'pay_out'
