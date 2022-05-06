{% snapshot eor_health_providers_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = "eor_id || ' - ' || health_provider_id",
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    eor_id,
    health_provider_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('deel_public', 'eor_health_providers') }}
where _fivetran_deleted = false

{% endsnapshot %}
