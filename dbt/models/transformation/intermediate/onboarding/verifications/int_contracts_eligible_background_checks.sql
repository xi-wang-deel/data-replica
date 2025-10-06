-- int_contracts_eligible_background_checks

{{ config(
    materialized = 'table',
    schema = 'onboarding',
    unique_key = ['unique_key'],
    tags = ['hourly', 'product']
) }}

with contracts as (
    select
        contract_id,
        contract_oid,
        coalesce(worker_residential_country, contract_country) as country,
        created_at
    from {{ ref('int_contracts') }}
),

bgc_types as (
    select
        cont.contract_oid,
        concat('bgc_', item.third_party_name) as bgc_type,
        item.name as bgc_name,
        item.created_at as bgc_type_created_at
    from
        contracts as cont
        inner join {{ ref('stg_deel_verifications__background_check_individual_item_prices') }} as pri
            on cont.country = pri.country_code
        inner join {{ ref('stg_deel_verifications__background_check_individual_items') }} as item
            on pri.check_individual_item_id = item.check_individual_item_id
),

bgc_types_ado as (
-- a contract can have more than one submission for each BGC type, we only need the first one in this case
    select distinct
        bc.contract_oid,
        concat('bgc_', bc.name) as bgc_type,
        items.name as bgc_name,
        items.created_at as bgc_type_created_at
    from
        {{ ref('stg_deel_verifications__background_checks') }} as bc
        left join {{ ref('stg_deel_verifications__background_check_individual_items') }} as items
            on bc.name = items.third_party_name
    where bc.contract_oid is not null
),

bgc_spine as (
    select
        contract_oid,
        bgc_type,
        bgc_name,
        bgc_type_created_at
    from bgc_types

    union all

    -- using contract created date as every contract has been eligible for the feature as a whole since its creation
    select
        contract_oid,
        'background_checks' as bgc_type,
        'Background Checks' as bgc_name,
        created_at as bgc_type_created_at
    from contracts

    union all

    -- adding this union to take into account those contracts that have a BGC even though they are supposedly not eligible
    select
        contract_oid,
        bgc_type,
        bgc_name,
        bgc_type_created_at
    from bgc_types_ado
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['contract_oid', 'bgc_type']) }} as unique_key,
        contract_oid,
        bgc_type,
        bgc_name,
        bgc_type_created_at
    from
        bgc_spine
    -- getting the earliest date for each contract per BGC type, as this was the first time they were eligible for each BGC type
    qualify row_number() over (partition by contract_oid, bgc_type order by bgc_type_created_at asc nulls last) = 1
)

select *
from final
