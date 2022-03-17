{{ config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["transform"]
) }}

with invoice_root_ids as (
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

invoice_component_due_dates as (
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

invoice_component_deel_fees_aggregated as (
    select
        ir.invoice_id,
        sum(case when ic.contract_id in ('-208', '-207') then ic.amount else 0 end) as total_saas_fee_local_currency,
        sum(case when ic.contract_id = -211 then ic.amount else 0 end) as total_custom_domain_fee_local_currency,
        sum(case when ic.contract_id = -214 then ic.amount else 0 end) as total_equipment_fee_local_currency,
        sum(case when ic.contract_id = -215 then ic.amount else 0 end) as total_dpa_fee_local_currency,
        sum(case when ic.contract_id = -217 then ic.amount else 0 end) as total_outstanding_balance_local_currency,
        sum(case when ic.contract_id = -221 then ic.amount else 0 end) as total_deel_premium_fee_local_currency,
        sum(case when ic.contract_id < 0 then ic.amount else 0 end) as total_deel_fees_local_currency,
        sum(case when ic.contract_id > 0 then ic.amount else 0 end) as total_contractor_services_local_currency,
        sum(case when ic.contract_id in ('-208', '-207') then ic.amount_usd else 0 end) as total_saas_fee_usd,
        sum(case when ic.contract_id = -211 then ic.amount_usd else 0 end) as total_custom_domain_fee_usd,
        sum(case when ic.contract_id = -214 then ic.amount_usd else 0 end) as total_equipment_fee_usd,
        sum(case when ic.contract_id = -215 then ic.amount_usd else 0 end) as total_dpa_fee_usd,
        sum(case when ic.contract_id = -217 then ic.amount_usd else 0 end) as total_outstanding_balance_usd,
        sum(case when ic.contract_id = -221 then ic.amount_usd else 0 end) as total_deel_premium_fee_usd,
        sum(case when ic.contract_id < 0 then ic.amount_usd else 0 end) as total_deel_fees_usd,
        sum(case when ic.contract_id > 0 then ic.amount_usd else 0 end) as total_contractor_services_usd

from
    {{ active_snapshot('invoices_snapshot') }} as ir --- adding fact_invoices_real only
left join
    {{ ref('fact_invoice_components') }} as ic
    on ir.invoice_id = ic.real_invoice_id
group by 1
)

select 
    i.invoice_id,
    i.contract_id,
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
        when datediff('day', i.created_at, current_date()) > 30 then ' 30 days +'
        else to_char(i.created_at, 'yyyy-mm-dd')
    end as created_date_category, --Column for back-office cleanliness dashboard,

    -- Deel Internal Fees aggregated by Type coming from Invoice Components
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
    round(dfa.total_contractor_services_usd, 2) as total_contractor_services_usd

from 
    {{ active_snapshot('invoices_snapshot') }} i
    left join invoice_component_due_dates icdd
        on icdd.root_invoice_id = i.invoice_id
    left join invoice_component_deel_fees_aggregated as dfa
        on dfa.invoice_id = i.invoice_id
where
    coalesce(i.root_invoice_id, i.autopilot_root_invoice_id) is null
