{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["transform"]
)}}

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

conversion as (
    select
        fxt.conversion_date::date as fx_date,
        fxt.from_currency,
        fxt.to_currency,
        avg(fxt.rate) as rate
    from {{ ref('forex') }} fxt
    group by 1, 2, 3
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
    i.created_at,
    i.updated_at,

    cs.rate as fixerio_rate, -- for Finance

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
    end as created_date_category --Column for back-office cleanliness dashboard
from 
    {{ active_snapshot('invoices_snapshot') }} i
    left join invoice_component_due_dates icdd
        on icdd.invoice_id = i.invoice_id
    left join conversion as cs
        on i.issued_at::date = cs.fx_date
        and i.currency = cs.to_currency
where
    coalesce(i.root_invoice_id, i.autopilot_root_invoice_id) is not null
