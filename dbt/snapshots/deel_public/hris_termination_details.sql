{% snapshot deel_public__hris_termination_details_snapshot %}

{{
  config(
    tags = ['bi-daily'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    {{ dbt_utils.star(source('deel_public', 'hris_termination_details')) }},
    cast(null as timestamptz) as deleted_at
from
    {{ source('deel_public', 'hris_termination_details') }}

{% endsnapshot %}
