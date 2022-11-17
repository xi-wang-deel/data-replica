{% snapshot termination_reason_snapshot %}

{{ config(
    tags = ['hourly', 'termination_reason_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'termination_reason_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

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