{% snapshot eor_deposit_refunds_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'deposit_refund_id',
    strategy = 'timestamp',
    updated_at = '_fivetran_synced',
  )
}}

select 
    id as deposit_refund_id,
    eor_contract_id,
    refund_statement_id as refund_invoice_id,
    client_method_id,
    amount,
    total,
    refunded_off_platform as is_refunded_off_platform,
    confirmed_at,
    created_at,
    updated_at,
    deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('deel_public', 'eor_deposit_refunds') }}

{% endsnapshot %}
