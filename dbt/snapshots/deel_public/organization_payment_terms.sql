{% snapshot deel_public__organization_payment_terms_snapshot %}

{{
  config(
    tags = ['daily'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all'
  )
}}

select
    {{ dbt_utils.star(source('deel_public', 'organization_payment_terms')) }},
    cast(null as timestamptz) as deleted_at
from
    {{ source('deel_public', 'organization_payment_terms') }}

{% endsnapshot %}
