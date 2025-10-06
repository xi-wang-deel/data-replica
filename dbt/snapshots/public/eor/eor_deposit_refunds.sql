{% snapshot eor_deposit_refunds_snapshot %}

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'deposit_refund_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select 
    id as deposit_refund_id,
    eor_contract_id,
    refund_statement_id as refund_invoice_id,
    client_method_id,
    try_to_number(amount::varchar) as amount,
    try_to_number(total::varchar) as total,
    refunded_off_platform as is_refunded_off_platform,
    confirmed_at,
    created_at,
    updated_at,
    deleted_at,
    "_meta/op" = 'd' as _fivetran_deleted,
    _record_merged_at::timestamp_tz as _fivetran_synced
from 
    {{ source('deel_public_stream', 'eor_deposit_refunds') }}

{% endsnapshot %}
