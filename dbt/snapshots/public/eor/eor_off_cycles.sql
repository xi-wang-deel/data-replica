{% snapshot eor_off_cycles_snapshot %} -- should this be eor?

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'eor_off_cycle_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select 
    id as eor_off_cycle_id,
    contract_id,
    invoice_id,
    type,
    status,
    invoice_type,
    due::timestamp_tz as due,
    created_at::timestamp_tz as created_at,
    updated_at::timestamp_tz as updated_at,
    deleted_at::timestamp_tz as deleted_at,
    "_meta/op" = 'd' as _fivetran_deleted,
    _record_merged_at::timestamp_tz as _fivetran_synced
from
    {{ source('deel_public_stream', 'off_cycles') }}

{% endsnapshot %}
