{% snapshot provider_plans_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'provider_plan_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

select 
    id as provider_plan_id,
    benefit_provider_id,
    
    is_enabled,
    price,
    name,

    created_at,
    updated_at,
    null as deleted_at,

    _fivetran_deleted,
    _fivetran_synced
from 
    {{ source('deel_public', 'provider_plans') }}

{% endsnapshot %}
