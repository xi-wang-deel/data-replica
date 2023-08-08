
{% snapshot deel_payments__payment_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_payments',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

select
    {{ dbt_utils.star(source('deel_payments', 'payment')) }}
from
    {{ source('deel_payments', 'payment') }}

{% endsnapshot %}
