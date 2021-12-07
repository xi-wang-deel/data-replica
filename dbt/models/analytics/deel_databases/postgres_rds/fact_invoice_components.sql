{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["transform"]
)}}

select 
    invoice_id,
    'https://admin.deel.network/invoices/single/' || invoice_id as admin_dash_link,
    contract_id,
    contractor_profile_id,
    profile_id as client_profile_id,
    
    root_invoice_id as real_invoice_id,
    transaction_id,
    contractor_tx_id,
    team_id,
    eor_team_id,
    payment_method_id,
    
    reactivated_invoice_id,
    payments_transaction_id,
    automation_rule_id,
    invoice_oid,

    type,
    status,
    amount,
    case
        when currency_rates is null
        then null
        else amount / coalesce(currency_rates['rates'][currency],1)::numeric(38,8)
    end as amount_usd,
    actual_amount_paid,
    currency,
    payment_currency,
    exchange_fee,
    fee,
    deel_fee,
    payment_method_fees,
    payment_method,
    external_transaction_id,
    approval_required_reason,
    
    issued_at,
    paid_at,
    beneficiary_details,
    money_received_at,
    period_end,
    period_start,
    
    is_auto,
    is_early_paid,
    is_paid_to_contractor,
    adjustment,
    filename,
    ref,
    
    charge_back,
    terminate_contract_after_payment,
    preserve,
    description,
    cancellation_reason,
    cancelled_at,
    
    currency_rates,
    payment_fees,
    exchange_fees,
    created_at,
    updated_at,
    case
        when updated_at is null then null
        when date_part('day', updated_at) >= 25 then true
        when date_part('day', updated_at) < 25 then false
    end as invoice_updated_after_25th,
    case
        when datediff('day',created_at,current_date()) > 30 then ' 30 days +'
        else to_char(created_at,'yyyy-mm-dd')
    end as created_date_category --Column for back-office cleanliness dashboard
from 
    {{ active_snapshot('invoices_snapshot') }}
where
    root_invoice_id is not null
