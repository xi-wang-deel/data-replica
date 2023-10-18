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
    where
        true
        and is_contract_currently_active_now = true
        and contract_type = 'eor'
    group by 1, 2
)

select
    organization_id,
    count(distinct iff(contracts_active >= 5, country, null)) as count_countries_five_eor,
    count(distinct iff(contracts_active >= 3, country, null)) as count_countries_three_eor
from count_per_country
where contracts_active >= 3 -- min value needed for output
group by 1
