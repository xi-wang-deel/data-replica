{% snapshot fact_contracts_activity_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'unique_key',
    strategy = 'check',
    check_cols = 'all',
  )
}}

-- note this will only be run for 1-2 days for an investigation
select
    *
from
    {{ ref('fact_contracts_activity') }}
where
    date >= '2022-01-01'

{% endsnapshot %}
