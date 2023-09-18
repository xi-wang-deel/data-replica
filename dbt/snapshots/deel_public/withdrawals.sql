{% snapshot deel_public__withdrawals_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    id,
    status,
    created_at,
    paid_at,
    updated_at,
    _fivetran_deleted
from
    {{ source('deel_public', 'withdrawal') }}
where 1 = 2

{% endsnapshot %}
