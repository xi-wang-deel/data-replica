{% snapshot deel_public__employee_tax_documents_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- snapshot is disabled

select
    {{ dbt_utils.star(source('deel_public', 'employee_tax_documents')) }}
from
    {{ source('deel_public', 'employee_tax_documents') }}

{% endsnapshot %}
