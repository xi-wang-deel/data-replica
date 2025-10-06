{% snapshot deel_invoicing__line_item_snapshot %}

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
    {{ dbt_utils.star(source('deel_invoicing', 'line_item')) }},
    null as deleted_at
from
    {{ source('deel_invoicing', 'line_item') }}

{% endsnapshot %}
