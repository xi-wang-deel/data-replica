{% snapshot invoices_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'invoice_id',
    strategy = 'check',
    check_cols = ['_fivetran_synced', 'payment_amount', 'released_by_date']
  )
}}

select 
    id as invoice_id,
    contract_id,
    contractor_id as contractor_profile_id,
    user_id as profile_id,
    
    root_invoice_id,
    autopilot_root_invoice_id,
    internal_tx_id as transaction_id,
    contractor_tx_id,
    team_id,
    eor_team_id,
    payment_method_id,
    
    reactivated_id as reactivated_invoice_id,
    -- payments_transaction_id, -- Removed from PG
    automation_rule_id,
    invoice_id as invoice_oid,

    type,
    status,
    amount,
    payment_amount,
    actual_amount_paid,
    currency,
    payment_currency,
    exchange_fee,
    fee,
    deel_fee,
    payment_method_fees,
    payment_method,
    tx_id as external_transaction_id,
    approval_required_reason,
    
    issued_at,
    paid_at,
    released_by_date,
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
    
    rates as currency_rates,
    payment_fees as payment_fees,
    exchange_fees as exchange_fees,
    created_at,
    updated_at,
    deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('deel_public', 'invoice') }}

{% endsnapshot %}