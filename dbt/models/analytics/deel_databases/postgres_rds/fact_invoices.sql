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

-- Finance fields

with child_invoices_deel_fees_aggregated as (
    select
        pi.invoice_id,
        sum(case when ci.contract_id in ('-208', '-207') then ci.amount else 0 end) as total_saas_fee_local_currency,
        sum(case when ci.contract_id = -211 then ci.amount else 0 end) as total_custom_domain_fee_local_currency,
        sum(case when ci.contract_id = -214 then ci.amount else 0 end) as total_equipment_fee_local_currency,
        sum(case when ci.contract_id = -215 then ci.amount else 0 end) as total_dpa_fee_local_currency,
        sum(case when ci.contract_id = -217 then ci.amount else 0 end) as total_outstanding_balance_local_currency,
        sum(case when ci.contract_id = -221 then ci.amount else 0 end) as total_deel_premium_fee_local_currency,
        sum(case when ci.contract_id < 0 then ci.amount else 0 end) as total_deel_fees_local_currency,
        sum(case when ci.contract_id > 0 then ci.amount else 0 end) as total_contractor_services_local_currency,
        sum(case when ci.contract_id in ('-208', '-207') then ci.amount_usd else 0 end) as total_saas_fee_usd,
        sum(case when ci.contract_id = -211 then ci.amount_usd else 0 end) as total_custom_domain_fee_usd,
        sum(case when ci.contract_id = -214 then ci.amount_usd else 0 end) as total_equipment_fee_usd,
        sum(case when ci.contract_id = -215 then ci.amount_usd else 0 end) as total_dpa_fee_usd,
        sum(case when ci.contract_id = -217 then ci.amount_usd else 0 end) as total_outstanding_balance_usd,
        sum(case when ci.contract_id = -221 then ci.amount_usd else 0 end) as total_deel_premium_fee_usd,
        sum(case when ci.contract_id < 0 then ci.amount_usd else 0 end) as total_deel_fees_usd,
        sum(case when ci.contract_id > 0 then ci.amount_usd else 0 end) as total_contractor_services_usd
    from
        {{ ref('base_invoices') }} as pi --- adding fact_invoices_real only
        left join {{ ref('base_invoices') }} as ci
            on pi.invoice_id = ci.parent_invoice_id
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
        pivot (sum(total) for type in ('{{ "','".join(hourly_report_cols) }}'))
            as p (invoice_id, {{ ", ".join(hourly_report_cols) }})
    order by 1
),

active_contract_snapshot as (
        {{ active_snapshot('contract_snapshot') }}
),

deel_fees_related_contract_id as (
    select distinct
        i.invoice_id,
        case
            when i.contract_id in ('-207', '-208') then substring(i.description, position('for contract', i.description) + 13, position('for contract', i.description) + 21)
        end as saas_fees_contract_oid,
        case
            when i.contract_id in ('-214') then substring(i.description, position('for contract', i.description) + 13, position('for contract', i.description) + 21)
        end as equipment_fees_contract_oid,
        case
            when i.contract_id in ('-215') then substring(i.description, position('for contract', i.description) + 13, position('for contract', i.description) + 21)
        end as dpa_fees_contract_oid,
        case
            when i.contract_id in ('-217') then substring(i.description, position('from Payment', i.description) + 14, position('from Payment', i.description) + 21)
        end as outstanding_balance_payment_id,
        case
            when i.contract_id in ('-221') then substring(i.description, position('for contract', i.description) + 13, position('for contract', i.description) + 21)
        end as premium_fees_contract_oid,

        coalesce(saas_fees_contract_oid, equipment_fees_contract_oid, dpa_fees_contract_oid, premium_fees_contract_oid, cs.contract_oid) as transformed_contract_oid
    from
        {{ ref('base_invoices') }} as i
        left join active_contract_snapshot as cs
            on cs.contract_id = i.contract_id
    where i.contract_id in ('-207', '-208', '-214', '-215', '-217', '-221')
),

work_related_deel_fee as (
    -- This CTE is needed to have the correct contract_id on SaaS invoices (they have contract_id of -207, -208)
    select
        i.invoice_id,
        i.contract_id,
        i.issued_at,
        date_trunc('month', i.issued_at) as issued_month,
        cs.contract_id as saas_fees_contract_id,
        cs.contract_type as saas_fees_contract_type
    from
        {{ ref('base_invoices') }} as i
        join deel_fees_related_contract_id as dfrci
            on i.invoice_id = dfrci.invoice_id
        join active_contract_snapshot as cs
            on dfrci.transformed_contract_oid = cs.contract_oid
    where dfrci.saas_fees_contract_oid is not null
),

eor_invoices as (
    select i.invoice_id
    from
        {{ ref('base_invoices') }} as i
        left join active_contract_snapshot as cs
            on cs.contract_id = i.contract_id
    where
        -- eor contract
        cs.contract_type in ('eor', 'employee')
        -- or eor invoice type
        or i.type in ('EOR_DEPOSIT', 'EOR_FIRST_PAYMENT', 'EOR_TAX_RULING', 'EOR_TERMINATION_OFFCYCLE')
),

-- Added in PR 2445 ** THIS NEEDS TO NBE REVISED **
parent_paid_invoice_number_per_client as (
    select
        i.invoice_id,
        count(case when i.status = 'paid' then 1 end) over(partition by i.client_profile_id) as number_of_paid_parent_invoice_per_client,
        min(i.paid_at) over(partition by i.client_profile_id) as first_paid_date_per_client
    from {{ ref('base_invoices') }} i
    where i.parent_invoice_id is null
),

tms_amount_cross_check as (
    select
       r.deel_platform_id,
       round(sum(tt.amount),2) as tms_amount_in_lc,
       round(sum(tt.fee),2) as tms_fee_in_lc

    from
        {{ active_snapshot('treasury_reconciliations_snapshot') }} as r
    left join {{ active_snapshot('treasury_financial_transactions_snapshot') }} as tt
        on r.reconciliation_id = tt.reconciliation_id
    where r.deel_platform_type = 'Invoice'
    group by 1
)

-- Final select

select
    i.invoice_id,
    i.admin_dash_link,
    i.contract_id,
    i.parent_invoice_id,
    i.is_parent_invoice,
    i.contractor_profile_id,
    i.client_profile_id,
    i.transaction_id,
    i.contractor_tx_id,
    i.team_id,
    i.organization_id,
    i.eor_team_id,
    i.payment_method_id,
    i.organization_payment_terms_id,
    i.reactivated_invoice_id,
    i.payments_transaction_id,
    i.automation_rule_id,
    i.autopay_rule_id,
    i.invoice_oid,
    i.shield_msa_invoice_id,

    i.type,
    i.status,
    i.shield_shielded_status,
    i.amount,
    i.conversion_rate as fx_rate,
    i.payment_conversion_rate as fx_rate_payment,
    i.amount_usd,
    i.payment_amount_usd,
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
    i.is_paid,
    i.processed_at,
    i.released_by_date,
    i.beneficiary_details,
    i.money_received_at,
    i.payment_processed_at,

    i.period_end,
    i.period_start,
    i.is_early_paid,
    i.is_paid_to_contractor,
    i.adjustment,
    i.filename,
    i.ref,
    i.charge_back,
    i.terminate_contract_after_payment,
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
    i.is_full_refund,

    i.due_date,
    i.first_due_date,
    i.last_due_date,

    i.first_processing_at_status,
    i.first_client_compliance_review_approved_at,
    i.flag_currency_changed,
    i.flag_salary_changed_over_50_pct,
    i.is_invoice_amount_adjusted_after_issued,
    i.netx_description,
    i.netx_type,
    i.netx_days_until_payment_due,
    i.netx_due_date,
    i.saas_fee_service_report_period,

    -- Custom fields
    wrdf.saas_fees_contract_id,
    wrdf.saas_fees_contract_type,
    case
        when datediff('day', i.created_at, current_date()) > 30 then ' 30 days +'
        else to_char(i.created_at, 'yyyy-mm-dd')
    end as created_date_category,
    case
        when (i.status = 'processing'
                or (i.status = 'pending'
                    and i.shield_shielded_status = 'processing'))
            and i.contract_id > 0
            and i.amount > 0
            then 'processing'
        when i.status = 'pending'
            and i.shield_shielded_status = 'pending'
            and i.contract_id > 0
            and i.amount > 0
            and (current_timestamp() <= i.due_date
                or i.due_date is null)
            then 'pending'
        -- overdue if pending and past due date
        when i.status = 'pending'
            and i.shield_shielded_status = 'pending'
            and i.contract_id > 0
            and i.amount > 0
            and current_timestamp() > i.due_date then 'overdue'
    end as initial_receivable_status, -- create logic in fact_invoices as this uses a current timestamp (cannot be incremental)
    case
        when cs.contract_type in ('shield_msa', 'gp_client_agreement') and initial_receivable_status in ('pending', 'overdue') then null
        when cs.contract_type = 'gp_client_agreement' and initial_receivable_status = 'processing' then null
        else initial_receivable_status
    end as receivable_status,
    iff(receivable_status = 'overdue', true, false) as is_overdue,
    case
         when receivable_status = 'pending' and datediff(hour, i.due_date, current_timestamp()) / 24 <= 0 then '1) current'
         when receivable_status = 'overdue' and datediff(hour, i.due_date, current_timestamp()) / 24 between 0 and 4 then '2) overdue 0 - 4 days'
         when receivable_status = 'overdue' and datediff(hour, i.due_date, current_timestamp()) / 24 between 4 and 10 then '3) overdue 5 - 10 days'
         when receivable_status = 'overdue' and datediff(hour, i.due_date, current_timestamp()) / 24 between 10 and 15 then '4) overdue 11 - 15 days'
         when receivable_status = 'overdue' and datediff(hour, i.due_date, current_timestamp()) / 24 between 15 and 20 then '5) overdue 16 - 20 days'
         when receivable_status = 'overdue' and datediff(hour, i.due_date, current_timestamp()) / 24 between 20 and 30 then '6) overdue 21 - 30 days'
         when receivable_status = 'overdue' and datediff(hour, i.due_date, current_timestamp()) / 24 between 30 and 60 then '7) overdue 31 - 60 days'
         when receivable_status = 'overdue' and datediff(hour, i.due_date, current_timestamp()) / 24 between 60 and 90 then '8) overdue 61 - 90 days'
         when receivable_status = 'overdue' and datediff(hour, i.due_date, current_timestamp()) / 24 > 90 then '9) overdue 90+ days'
    end as current_overdue_category,

    -- Finance fields
    t.amount as early_payout_fee,
    t.amount / i.conversion_rate as early_payout_fee_usd,
    rci.transformed_contract_oid,
    rci.outstanding_balance_payment_id,
    coalesce(cs_internal.contractor_profile_id, i.contractor_profile_id) as transformed_contractor_profile_id,
    coalesce(cs_internal.client_profile_id, i.client_profile_id) as transformed_client_profile_id,
    round(tmsc.tms_amount_in_lc + tmsc.tms_fee_in_lc - i.payment_amount,2) as tms_vs_invoice_lc_amount_delta,
    case
        when tms_vs_invoice_lc_amount_delta > 5 then 'Overpaid'
        when tms_vs_invoice_lc_amount_delta < -5 then 'Underpaid'
        when tms_vs_invoice_lc_amount_delta is null then 'No TMS Tx'
        else 'TMS Fully Paid'
    end as tms_vs_invoice_lc_amount_check_category,

    --hourly_report_pivoted fields for finance csv tables
    {% for col in hourly_report_cols -%}
    hrp.{{ col }},
    {% if col == 'pro_rata' %}(i.amount / nullif((i.amount + abs(hrp.{{ col }})),0)) as pro_rata_percentage, {% endif %}
    round(hrp.{{ col }} / i.conversion_rate, 2) as {{ col }}_usd,
    {% endfor %}

    -- Deel Internal Fees aggregated by type
    dfa.total_saas_fee_local_currency,
    dfa.total_custom_domain_fee_local_currency,
    dfa.total_equipment_fee_local_currency,
    dfa.total_dpa_fee_local_currency,
    dfa.total_outstanding_balance_local_currency,
    dfa.total_deel_premium_fee_local_currency,
    dfa.total_contractor_services_local_currency,
    dfa.total_deel_fees_local_currency,
    dfa.total_saas_fee_usd,
    dfa.total_custom_domain_fee_usd,
    dfa.total_equipment_fee_usd,
    dfa.total_dpa_fee_usd,
    dfa.total_outstanding_balance_usd,
    dfa.total_deel_premium_fee_usd,
    dfa.total_deel_fees_usd,
    round(dfa.total_contractor_services_usd, 2) as total_contractor_services_usd,

    -- Invoice flags
    iff(eori.invoice_id is null, false, true) as is_eor_invoice,
    iff(pinpc.number_of_paid_parent_invoice_per_client = 0
        or (pinpc.number_of_paid_parent_invoice_per_client = 1
            and i.status = 'paid'),
        true, false) as is_first_time_parent_invoice_per_client,
    iff(pinpc.number_of_paid_parent_invoice_per_client = 0
        or (pinpc.number_of_paid_parent_invoice_per_client = 1
            and i.status = 'paid')
        or i.paid_at = pinpc.first_paid_date_per_client
        or i.cancelled_at < pinpc.first_paid_date_per_client
        or i.updated_at < pinpc.first_paid_date_per_client,
        true, false) as was_ever_first_time_parent_invoice_per_client

from
    {{ ref('base_invoices') }} i
    -- Finance fields
    left join {{ active_snapshot('transactions_snapshot') }} t
        on t.invoice_id = i.invoice_id
        and t.contract_id = -204 -- early payout
        and t.transaction_type = 'pay_out'
    left join deel_fees_related_contract_id as rci
        on rci.invoice_id = i.invoice_id
    left join active_contract_snapshot as cs_internal
        on cs_internal.contract_oid = rci.transformed_contract_oid
    left join active_contract_snapshot as cs
        on cs.contract_id = i.contract_id
        and cs.contract_id > 0
    left join hourly_report_pivoted as hrp
        on hrp.invoice_id = i.invoice_id
    left join child_invoices_deel_fees_aggregated as dfa
        on dfa.invoice_id = i.invoice_id
    left join eor_invoices eori
        on eori.invoice_id = i.invoice_id
    left join parent_paid_invoice_number_per_client pinpc
        on pinpc.invoice_id = i.invoice_id
    left join tms_amount_cross_check as tmsc
        on tmsc.deel_platform_id = i.invoice_id
    left join work_related_deel_fee as wrdf
        on wrdf.invoice_id = i.invoice_id
where
    {{ filter_out_test_profile_id('i.contractor_profile_id') }} -- TODO: this should be only in one place before/after snapshot
    and {{ filter_out_test_profile_id('i.client_profile_id') }} -- TODO: this should be only in one place before/after snapshot
    and {{ filter_out_test_contract_id('i.contract_id') }} -- TODO: this should be only in one place before/after snapshot
