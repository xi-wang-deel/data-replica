{% snapshot deel_public__worker_document_requirements_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    {{ dbt_utils.star(source('deel_public', 'worker_document_requirements')) }},
    null as deleted_at
from
    {{ source('deel_public', 'worker_document_requirements') }}

{% endsnapshot %}