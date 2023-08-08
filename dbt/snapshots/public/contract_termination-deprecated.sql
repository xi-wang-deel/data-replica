{% snapshot contract_termination_snapshot %}

{{ config(
    tags = ['hourly', 'contract_termination_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'contract_termination_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this model is disabled - refer to deel_public__contract_terminations_snapshot for current snapshot

select
    id as contract_termination_id,
    description,
    initiated_by_side,
    termination_reason_id,
    initiated_by_profile_id,
    contract_id,
    cast(null as timestamptz) as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'contract_terminations') }}


{% endsnapshot %}
