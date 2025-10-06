
{% snapshot pro_rata_payment_snapshot %}

{{ config(
    tags = ['hourly', 'payment_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'payment_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false,
  )
}}

-- this snapshot is disabled

select
    id as payment_id,
    daily_rate,
    total,
    work_week_start,
    work_week_end,
    calculation_type,
    custom_amount,
    cycle_work_days,
    original_cycle_start,
    cycle_start,
    cycle_end,
    profile_id,
    type,
    remaining_days,
    filename,
    created_at,
    updated_at,
    cast(null as timestamptz) as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'pro_rata_payments') }}

{% endsnapshot %}
