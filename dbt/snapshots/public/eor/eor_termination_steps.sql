{% snapshot eor_termination_steps_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'termination_step_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    id as termination_step_id,
    owner,
    data,
    eor_termination_id,
    label,
    confirmed_by,
    template_id,
    confirmed_at,
    status,
    "ORDER" as step_order,
    created_at,
    updated_at,
    deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'eor_termination_steps') }}

{% endsnapshot %}