{% snapshot deel_public__service_reports_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all'
  )
}}


select
    {{ dbt_utils.star(source('deel_public', 'servicereports')) }}
from
    {{ source('deel_public', 'servicereports') }}

{% endsnapshot %}
