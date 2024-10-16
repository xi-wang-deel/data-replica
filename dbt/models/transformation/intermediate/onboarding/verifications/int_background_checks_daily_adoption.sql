-- int_background_checks_daily_adoption

{{ config(
    materialized = 'table',
    schema = 'onboarding',
    unique_key = ['unique_key'],
    tags = ['hourly', 'product']
) }}

with base_date as (
    select date
    from
        {{ ref('int_date') }}
    where
        date <= current_date
),

contracts as (
    select
        contract_oid,
        created_at,
        organization_id,
        country
    from {{ ref('int_contracts') }}
    where activated_at is not null
),

contract_spine as (
    select
        dat.date,
        contracts.contract_oid,
        contracts.created_at,
        contracts.country,
        contracts.organization_id
    from
        base_date as dat
        inner join contracts
            on dat.date >= contracts.created_at::date
),

bgc_types as (
-- a contract can have more than one submission for each BGC type, we only need the first one in this case
    select
        contract_oid,
        name,
        created_at
    from
        {{ ref('stg_deel_verifications__background_checks') }}
    qualify row_number() over (partition by contract_oid, name order by created_at asc) = 1
),

bgc as (
-- a contract can have more than one BGC, we only need the first one in this case
    select
        contract_oid,
        created_at
    from
        {{ ref('stg_deel_verifications__background_checks') }}
    qualify row_number() over (partition by contract_oid order by created_at asc) = 1
),

bgc_types_spine as (
-- this spine takes into account the last three contracts created per organization that are eligible for a bgc type
    select
        ic.organization_id,
        ic.contract_oid,
        ic.date,
        item.third_party_name as name,
        bgc.contract_oid is not null as has_background_check
    from
        contract_spine as ic
        inner join {{ ref('stg_deel_verifications__background_check_individual_item_prices') }} as pri
            on
                ic.country = pri.country_code
                and
                ic.date >= pri.created_at::date
        inner join {{ ref('stg_deel_verifications__background_check_individual_items') }} as item
            on pri.check_individual_item_id = item.check_individual_item_id
        left join bgc_types as bgc
            on
                ic.contract_oid = bgc.contract_oid
                and
                ic.date >= bgc.created_at::date
                and
                item.third_party_name = bgc.name
    qualify row_number() over (partition by ic.organization_id, ic.date, item.third_party_name order by ic.created_at desc) < 4
),

bgc_spine as (
-- this spine takes into account the last three contracts created per organization as we are checking the feature overall
    select
        ic.organization_id,
        ic.contract_oid,
        ic.date,
        'background_checks' as name,
        bgc.contract_oid is not null as has_background_check
    from
        contract_spine as ic
        left join bgc
            on
                ic.contract_oid = bgc.contract_oid
                and
                ic.date >= bgc.created_at::date
    qualify row_number() over (partition by ic.organization_id, ic.date order by ic.created_at desc) < 4
),

bgc_unions as (
    select *
    from bgc_types_spine

    union all

    select *
    from bgc_spine
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['contract_oid', 'date', 'name']) }} as unique_key,
        organization_id,
        contract_oid,
        date,
        name as bgc_name,
        has_background_check
    from bgc_unions
)

select *
from final
