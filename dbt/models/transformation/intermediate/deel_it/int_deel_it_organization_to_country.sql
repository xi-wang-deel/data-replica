-- int_deel_it_organization_to_country

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

/*
We don't get a default billing entity country code for all
organizations - organizations that are on trial accounts
or have been archived wont have a county, but do have
current or historic revenue. We therefore need to determine
a region to map their revenue to. We therefore patch it
with the following strategy:
1. If we have default billing entity then use that
2. If we have any contracts with billing entities that have
addresses, then use those addresses, preferring that with the
most contracts
3. If we have ANY billing entities with addresses for this org
then use one at random
4. If we do NOT have ANY billing entities with addresses, us
the country with the most end users
*/

with organizations as (

    select id as organization_id
    from {{ ref('stg_deel_it_public__organizations') }}

),

billing_entities as (

    select
        id,
        created_at,
        organization_id,
        is_default,
        billing_entity_country_code as country_code
    from {{ ref('int_deel_it_billing_entities') }}

),

default_billing_entities as (

    select
        organization_id,
        country_code
    from billing_entities
    where is_default = true

),

active_contracts as (

    select
        id as contract_id,
        organization_id,
        billing_entity_id
    from {{ ref('int_deel_it_contracts') }}

),

_most_frequent_contracted_billing_entity as (

    select
        active_contracts.organization_id,
        billing_entities.country_code,
        row_number() over (
            partition by active_contracts.organization_id
            order by
                count(distinct active_contracts.contract_id) desc,
                billing_entities.country_code asc
        ) as idx_country_contract_count_desc
    from active_contracts
        left join billing_entities
            on active_contracts.billing_entity_id = billing_entities.id
    where billing_entities.country_code is not null
    group by 1, 2

),

most_frequent_contracted_billing_entity as (

    select
        organization_id,
        country_code
    from _most_frequent_contracted_billing_entity
    where idx_country_contract_count_desc = 1

),

final as (

    select
        organizations.organization_id,
        coalesce(
            default_billing_entities.country_code,
            most_frequent_contracted_billing_entity.country_code
        ) as country_code,
        case
            when default_billing_entities.country_code is not null then 1
            when most_frequent_contracted_billing_entity.country_code is not null then 2
            else 3
        end as priority_order
    from organizations
        left join default_billing_entities
            on organizations.organization_id = default_billing_entities.organization_id
        left join most_frequent_contracted_billing_entity
            on organizations.organization_id = most_frequent_contracted_billing_entity.organization_id

)

select
    organization_id,
    country_code
from final
where country_code is not null
qualify row_number() over (
    partition by organization_id
    order by
        priority_order asc,
        country_code asc
) = 1
