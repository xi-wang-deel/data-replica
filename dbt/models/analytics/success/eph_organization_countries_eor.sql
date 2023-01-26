{{
  config(
    materialized = 'ephemeral',
    schema = 'success',
    tags = ['hourly']
  )
}}

with count_per_country as (
    select
        organization_id,
        country,
        count(*) as contracts_active
    from {{ ref('fact_contracts') }}
    where true
        and is_active_now = true
        and contract_type_group = 'eor'
    group by 1, 2
    having contracts_active >= 5
)

select
    organization_id,
    count(distinct country) as count_countries_five_eor
from count_per_country
group by 1
