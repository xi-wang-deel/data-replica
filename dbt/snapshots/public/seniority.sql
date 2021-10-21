{% snapshot seniority_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'seniority_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select
    id as seniority_id,
    level as seniority_level,
    name as seniority_name,
    enabled,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from
    {{ source('postgres_rds_public', 'seniority') }}

{% endsnapshot %}