{% snapshot health_providers_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'health_provider_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}


select 
    id as health_provider_id,
    name,
    home_page_url,
    created_at,
    updated_at,
    deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('postgres_rds_public', 'health_providers') }}

{% endsnapshot %}