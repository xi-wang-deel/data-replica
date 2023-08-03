{% snapshot health_plans_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'health_plan_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- snapshot is disabled

select 
    id as health_plan_id,
    health_plan_group_id,
    name,
    price,
    currency,
    index,
    is_enabled,
    created_at,
    updated_at,
    deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from 
    {{ source('deel_public', 'health_plans') }}

{% endsnapshot %}
