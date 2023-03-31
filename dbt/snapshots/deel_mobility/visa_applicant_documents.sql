{% snapshot deel_mobility__visa_applicant_documents_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_mobility',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    {{ dbt_utils.star(source('deel_mobility', 'visa_applicant_documents')) }},
    cast(null as timestamptz) as deleted_at
from
    {{ source('deel_mobility', 'visa_applicant_documents') }}

{% endsnapshot %}
