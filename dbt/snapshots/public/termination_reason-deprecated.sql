{% snapshot termination_reason_snapshot %}

{{ config(
    tags = ['hourly', 'termination_reason_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'termination_reason_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this model is disabled - refer to deel_public__termination_reasons_snapshot for current snapshot

select
    id as termination_reason_id,
    name as termination_reason,
    type,
    frequency,
    cast(null as timestamptz) as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'termination_reasons') }}


{% endsnapshot %}
