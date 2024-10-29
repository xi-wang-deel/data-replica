{% snapshot deel_eor_experience__one_off_payments_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_eor_experience',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
    enabled = False
  )
}}

select
    {{ dbt_utils.star(source('deel_eor_experience', 'one_off_payments')) }},
    null as deleted_at
from
    {{ source('deel_eor_experience', 'one_off_payments') }}

{% endsnapshot %}
