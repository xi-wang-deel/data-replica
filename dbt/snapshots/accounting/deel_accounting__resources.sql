{% snapshot deel_accounting__resources_snapshot %}

{{ config(
    tags = ['hourly', 'hr_snapshot', 'snapshot'],
    target_schema = 'deel_accounting',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    {{ dbt_utils.star(source('deel_accounting', 'resources')) }}
from
    {{ source('deel_accounting', 'resources') }}

{% endsnapshot %}