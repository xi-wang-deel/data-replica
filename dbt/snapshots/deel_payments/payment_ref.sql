
{% snapshot deel_payments__payment_ref_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_payments',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    {{ dbt_utils.star(source('deel_payments', 'payment')) }}
from
    {{ source('deel_payments', 'payment') }}

{% endsnapshot %}
