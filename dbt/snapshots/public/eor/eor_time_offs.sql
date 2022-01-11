{% snapshot eor_time_offs_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'eor_time_off_id',
    strategy = 'timestamp',
    updated_at = '_fivetran_synced',
  )
}}

select 
    id as eor_time_off_id,
    contractid as contract_id,
    status,
    "FROM" as time_off_start,
    "TO" as time_off_end,
    reason,
    ispaid as is_paid,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('deel_public', 'timeoffs') }}

{% endsnapshot %}