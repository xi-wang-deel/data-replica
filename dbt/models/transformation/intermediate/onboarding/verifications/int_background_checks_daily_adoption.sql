-- int_background_checks_daily_adoption.sql

{{ config(
    materialized = 'incremental',
    schema = 'onboarding',
    unique_key = ['unique_key'],
    tags = ['daily'],
    incremental_strategy = 'delete+insert',
    on_schema_change = 'fail',
    transient = false
) }}

with base_date as (
    select date
    from {{ ref('int_date') }}
    where
        date <= current_date
        and date >= '2019-01-16'
    {% if is_incremental() %}
        and date >= dateadd(day, -7, current_date)
    {% endif %}
),

contracts as (
    select
        contracts.contract_oid,
        contracts.created_at as created_at_timestamp,
        contracts.created_at::date as created_at,
        contracts.organization_id
    from {{ ref('int_contracts') }} as contracts
    where contracts.activated_at is not null
),

eligible_bgc as (
    select *
    from {{ ref('int_contracts_eligible_background_checks') }}
    where bgc_type != 'background_checks'
),

contract_spine as (
-- we use this instead of int_contracts_activity as we want to generate rows even when the contract has ended
    select
        dat.date,
        contracts.contract_oid,
        contracts.created_at,
        contracts.created_at_timestamp,
        contracts.organization_id
    from
        base_date as dat
        inner join contracts
            on dat.date >= contracts.created_at
),

bgc_types as (
-- a contract can have more than one submission for each BGC type, we only need the first one in this case
    select
        contract_oid,
        concat('bgc_', name) as bgc_type,
        created_at::date as created_date
    from {{ ref('stg_deel_verifications__background_checks') }}
    qualify row_number() over (partition by contract_oid, name order by created_at asc) = 1
),

bgc as (
-- a contract can have more than one BGC, we only need the first one in this case
    select
        contract_oid,
        created_at::date as created_date
    from {{ ref('stg_deel_verifications__background_checks') }}
    qualify row_number() over (partition by contract_oid order by created_at asc) = 1
),

bgc_types_spine as (
-- this spine takes into account the last three contracts created per organization that are eligible for a bgc type
    select
        ic.organization_id,
        ic.contract_oid,
        ic.date,
        bgc_types.bgc_type,
        bgc.contract_oid is not null as has_background_check
    from
        contract_spine as ic
        inner join eligible_bgc as bgc_types
            on
                ic.contract_oid = bgc_types.contract_oid
                and
                ic.date >= bgc_types.bgc_type_created_at
        left join bgc_types as bgc
            on
                ic.contract_oid = bgc.contract_oid
                and
                ic.date >= bgc.created_date
                and
                bgc_types.bgc_type = bgc.bgc_type
    qualify row_number() over (partition by ic.organization_id, ic.date, bgc_types.bgc_type order by ic.created_at_timestamp desc) < 4
),

bgc_spine as (
-- this spine takes into account the last three contracts created per organization as we are checking the feature overall
    select
        ic.organization_id,
        ic.contract_oid,
        ic.date,
        'background_checks' as bgc_type,
        bgc.contract_oid is not null as has_background_check
    from
        contract_spine as ic
        left join bgc
            on
                ic.contract_oid = bgc.contract_oid
                and
                ic.date >= bgc.created_date
    qualify row_number() over (partition by ic.organization_id, ic.date order by ic.created_at_timestamp desc) < 4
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
        {{ dbt_utils.generate_surrogate_key(['contract_oid', 'date', 'bgc_type']) }} as unique_key,
        organization_id,
        contract_oid,
        date,
        bgc_type as bgc_name,
        has_background_check
    from bgc_unions
)

select *
from final
