{% snapshot deel_public__client_balance_transactions_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false,
  )
}}

-- this snapshot is disabled

select
    {{ dbt_utils.star(source('deel_public', 'client_balance_transactions')) }},
    null as deleted_at
from
    {{ source('deel_public', 'client_balance_transactions') }}

{% endsnapshot %}
