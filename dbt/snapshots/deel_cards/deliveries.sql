{% snapshot deel_cards__deliveries_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_cards',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all'
  )
}}

select
    {{ dbt_utils.star(source('deel_cards', 'deliveries')) }}
from
    {{ source('deel_cards', 'deliveries') }}

{% endsnapshot %}
