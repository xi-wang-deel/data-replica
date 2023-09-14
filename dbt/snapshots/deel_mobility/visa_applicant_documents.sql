{% snapshot deel_mobility__visa_applicant_documents_snapshot %}

{{
  config(
    tags = ['bi_daily'],
    target_schema = 'deel_mobility',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    {{ dbt_utils.star(source('deel_mobility', 'visa_applicant_documents')) }}
from
    {{ source('deel_mobility', 'visa_applicant_documents') }}

{% endsnapshot %}
