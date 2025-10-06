{% snapshot withdrawal_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'withdrawal_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false,
  )
}}

-- this model is disabled and deprecated

select
    id as withdrawal_id,
    automation_rule_id,
    internal_tx_id as transaction_id,
    tx_id as external_transaction_id,
    status,
    reference,
    payment_method,
    
    payload,
    rates,
    withdrawal_method,
    settlement_amount,
    paid_at,
    revenue,
    used_psp,
    
    settlement_currency,
    purpose,
    approval_required_reason,
    client_method,
    
    created_at,
    updated_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public_stream', 'withdrawal') }}

{% endsnapshot %}
