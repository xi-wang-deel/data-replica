{% snapshot credit_period_multipliers_snapshot %}

{{ config(
    tags = ['daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'DBT_revenue',
    unique_key = 'composite_key',
    strategy = 'check',
    check_cols = 'all',
    enabled = False
  )
}}

select
    _row as row_id,
    segment || '-' || region || '-' || window_days_from || '-' || window_days_to || '-' || valid_from as composite_key,
    segment,
    region,
    window_days_from::number as window_days_from,
    window_days_to::number as window_days_to,
    multiplier::float as multiplier,
    valid_from::text as valid_from,
    valid_to::text as valid_to,
    inserted_at::timestamp_tz as _fivetran_synced
from {{ source('google_sheets_inhouse_ingestion', 'credit_period_multipliers') }}

{% endsnapshot %}
