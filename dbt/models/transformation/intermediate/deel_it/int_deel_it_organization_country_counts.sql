-- int_deel_it_organization_country_counts

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with organizations as (

    select id as organization_id
    from {{ ref('stg_deel_it_public__organizations') }}

),

active_contracts as (

    select
        id as contract_id,
        organization_id
    from {{ ref('int_deel_it_contracts') }}

),

contract_to_country as (

    select
        contract_id,
        contract_location_country_code as country_code,
        contract_location_country_name as country_name,
        contract_location_region as region,
        contract_location_is_core as is_core
    from {{ ref('int_deel_it_contract_to_user_location') }}

),

final as (

    select
        organizations.organization_id,
        count(distinct contract_to_country.region) as count_contract_regions,
        count(distinct contract_to_country.country_code) as count_contract_countries
    from organizations
        left join active_contracts
            on organizations.organization_id = active_contracts.organization_id
        left join contract_to_country
            on active_contracts.contract_id = contract_to_country.contract_id
    group by organizations.organization_id

)

select * from final
