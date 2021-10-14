{% snapshot withdraw_method_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'withdraw_method_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select
    id as withdraw_method_id,
    payment_method,
    user_id profile_id,
    integration_id,
    payload,
    is_default,
    status,

    created_at,
    deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('postgres_rds_public', 'withdraw_method') }}

{% endsnapshot %}