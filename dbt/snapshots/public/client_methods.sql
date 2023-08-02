{% snapshot client_methods_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'client_method_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false,
  )
}}

-- this snapshot is disabled

select
    id as client_method_id,
    user_id as profile_id,
    is_default,
    payment_method,
    payload,

    created_at,
    updated_at,
    deleted_at,
    
    _fivetran_deleted,
    _fivetran_synced
from 
    {{ source('deel_public', 'client_methods') }}

{% endsnapshot %}
