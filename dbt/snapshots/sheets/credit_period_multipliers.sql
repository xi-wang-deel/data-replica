{% snapshot credit_period_multipliers_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'dbt_revenue',
    unique_key = 'composite_key',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    _row as row_id,
    segment || '-' || region || '-' || window_days_from || '-' || window_days_to || '-' || valid_from as composite_key,
    segment,
    region,
    window_days_from,
    window_days_to,
    multiplier,
    valid_from,
    valid_to,
    _fivetran_synced
from {{ source('google_sheets', 'credit_period_multipliers') }}

{% endsnapshot %}