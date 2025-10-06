{% snapshot deel_cards__replacement_cards_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_cards',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

select
    {{ dbt_utils.star(source('deel_cards', 'replacement_cards')) }},
    null as deleted_at
from
    {{ source('deel_cards', 'replacement_cards') }}

{% endsnapshot %}
