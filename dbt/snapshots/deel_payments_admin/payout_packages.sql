{% snapshot deel_payments_admin__payout_packages_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_payments_admin',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

select
    {{ dbt_utils.star(source('deel_payments_admin', 'payout_packages')) }},
    null as deleted_at
from
    {{ source('deel_payments_admin', 'payout_packages') }}

{% endsnapshot %}
