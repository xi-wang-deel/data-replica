{% snapshot deel_public__ba_contract_benefits_snapshot %}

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
    {{ dbt_utils.star(source('deel_benefits', 'contract_benefits')) }}
from
    {{ source('deel_benefits', 'contract_benefits') }}

-- Use these contstraints to get current data and make a snapshot out of it.
-- Querying from the raw table without these constraints will also yield a snapshot-like model produced in postgres
where effective_from <= current_timestamp
    and (effective_to > current_timestamp or effective_to is null)
    and asserted_from <= current_timestamp
    and (asserted_to > current_timestamp or asserted_to is null)

{% endsnapshot %}