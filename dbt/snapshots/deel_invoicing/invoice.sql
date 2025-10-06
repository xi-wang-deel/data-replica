{% snapshot deel_invoicing__invoice_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_invoicing',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

select
    {{ dbt_utils.star(source('deel_invoicing', 'invoice')) }},
    null as deleted_at
from
    {{ source('deel_invoicing', 'invoice') }}

{% endsnapshot %}
