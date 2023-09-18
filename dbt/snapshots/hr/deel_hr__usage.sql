{% snapshot deel_hr__usage_snapshot %}

{{ config(
    tags = ['hourly', 'hr_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- deactivating this snapshot, it is not used. The source data is a snapshot

select {{ dbt_utils.star(source('deel_public', 'hris_usage_snapshots')) }}
from {{ source('deel_public', 'hris_usage_snapshots') }}

{% endsnapshot %}
