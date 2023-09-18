{% snapshot eor_employee_onboarding_statuses_snapshot %}

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'status_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    id as status_id,
    country,
    friendly_name,
    updated_at,
    parent_id,
    name,
    created_at,
    deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'eor_employee_onboarding_statuses') }}

{% endsnapshot %}
