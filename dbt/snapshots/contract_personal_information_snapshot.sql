{% snapshot contract_personal_information_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'contract_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

-- note this will only be run for 1-2 days for an investigation
select
    *
from
    {{ ref('contract_personal_information') }}

{% endsnapshot %}
