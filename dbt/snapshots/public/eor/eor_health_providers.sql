{% snapshot eor_health_providers_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = "eor_id || ' - ' || health_provider_id",
    strategy = 'timestamp',
    updated_at='_fivetran_synced',
  )
}}

select
    eor_id,
    health_provider_id,

    cast(null as timestamptz) as deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from {{ source('deel_public', 'eor_health_providers') }}

{% endsnapshot %}
