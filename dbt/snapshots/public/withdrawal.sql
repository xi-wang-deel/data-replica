{% snapshot withdrawal_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'withdrawal_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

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
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('postgres_rds_public', 'withdrawal') }}

{% endsnapshot %}