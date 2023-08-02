
{% snapshot bts_payment_request_snapshot %}

{{ config(
    tags = ['hourly', 'payment_snapshot', 'snapshot'],
    target_schema = 'deel_bts',
    unique_key = 'request_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false,
  )
}}

-- this snapshot is disabled

select 
    id as request_id,
    amount,
    data,
    purpose,
    uuid,
    currency,
    status,
    created_at,
    updated_at,
    deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_bts', 'paymentrequests') }}

{% endsnapshot %}
