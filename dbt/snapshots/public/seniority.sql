{% snapshot seniority_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'seniority_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false,
  )
}}

-- this snapshot is disabled

select
    id as seniority_id,
    level as seniority_level,
    name as seniority_name,
    enabled as is_enabled,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'seniority') }}

{% endsnapshot %}
