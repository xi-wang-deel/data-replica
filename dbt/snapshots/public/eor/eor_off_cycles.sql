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
    due,
    created_at,
    updated_at,
    deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'off_cycles') }}

{% endsnapshot %}
