{% snapshot eor_off_cycles_snapshot %} -- should this be eor?

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'eor_off_cycle_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select 
    id as eor_off_cycle_id,
    contract_id,
    invoice_id,
    type,
    invoice_type,
    due,
    created_at,
    updated_at,
    deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('deel_public', 'off_cycles') }}

{% endsnapshot %}
