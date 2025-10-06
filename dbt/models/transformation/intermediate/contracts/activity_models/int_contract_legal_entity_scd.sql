-- int_contract_legal_entity_scd.sql

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['daily'],
    unique_key = 'unique_key'
) }}

with eor_contract_snapshot as (
    select
        eorcs.contract_id,
        c.contract_oid,
        c.contract_type,
        c.contract_type_main,
        eor.legal_entity_id as contract_owning_legal_entity_id,
        eor.country as contract_owning_legal_entity_country,
        eorcs.dbt_valid_from::timestamp_tz as effective_from,
        lag(eor.legal_entity_id)
            over (partition by eorcs.contract_id order by eorcs.dbt_valid_from::timestamp_tz asc)
            as lag_contract_owning_legal_entity_id
    from {{ ref('eor_contract_snapshot') }} as eorcs
        inner join {{ ref('stg_deel_public_eor__eors') }} as eor
            on eorcs.eor_id = eor.eor_id
        inner join {{ ref('stg_deel_public__contract') }} as c
            on eorcs.contract_id = c.contract_id
    where
        eorcs._fivetran_deleted = false
        -- only contracts with entity id
        and eor.legal_entity_id is not null
),

non_eor_contract_snapshot as (
    -- for IC SHIELD and other contracts, except EOR, the client_legal_entity_id is the contract_owning_legal_entity_id
    select
        cs.contract_id,
        cs.contract_oid,
        c.contract_type,
        c.contract_type_main,
        cs.client_legal_entity_id as contract_owning_legal_entity_id,
        null as contract_owning_legal_entity_country, -- Adding null field to do union all below. Adding country in final cte for IC SHIELD
        cs.dbt_valid_from::timestamp_tz as effective_from,
        lag(cs.client_legal_entity_id)
            over (partition by cs.contract_id order by cs.dbt_valid_from::timestamp_tz asc)
            as lag_contract_owning_legal_entity_id
    from {{ ref('contract_snapshot') }} as cs
        inner join {{ ref('stg_deel_public__contract') }} as c
            on cs.contract_id = c.contract_id
    where
        -- non deleted records only
        cs.deleted_at is null
        and cs._fivetran_deleted = false
        and c.contract_type != 'eor'
        -- only contracts with entity id
        and cs.client_legal_entity_id is not null
),

changed_eor_entity as (
    -- getting only records where the contract changed the contract_owning_legal_entity_id
    -- effective_from date of the lead entity will be the effective_to date of the record
    select * exclude (lag_contract_owning_legal_entity_id)
    from eor_contract_snapshot
    where
        contract_owning_legal_entity_id != lag_contract_owning_legal_entity_id
        or lag_contract_owning_legal_entity_id is null
),

changed_non_eor_entity as (
    -- getting only records where the contract changed the contract_owning_legal_entity_id
    -- effective_from date of the lead entity will be the effective_to date of the record
    select * exclude (lag_contract_owning_legal_entity_id)
    from non_eor_contract_snapshot
    where
        contract_owning_legal_entity_id != lag_contract_owning_legal_entity_id
        or lag_contract_owning_legal_entity_id is null
),

eor_entity_scd as (
    select
    -- the last (active) records will have effective_from = null. Coalescing to have a date in future
        *,
        coalesce(lead(effective_from) over (partition by contract_id order by effective_from asc) - interval '1 day', '2999-01-01') as effective_to
    from changed_eor_entity
),

non_eor_entity_scd as (
    select
    -- the last (active) records will have effective_from = null. Coalescing to have a date in future
        *,
        coalesce(lead(effective_from) over (partition by contract_id order by effective_from asc) - interval '1 day', '2999-01-01') as effective_to
    from changed_non_eor_entity
),

unioned_contracts as (
    select * from eor_entity_scd
    union all
    select * from non_eor_entity_scd
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['uc.contract_id', 'uc.contract_owning_legal_entity_id', 'uc.effective_from']) }} as unique_key,
        uc.contract_id,
        uc.contract_oid,
        uc.contract_owning_legal_entity_id,

        -- Strings
        uc.contract_type,
        uc.contract_type_main,
        le.name as contract_owning_legal_entity_name,
        coalesce(uc.contract_owning_legal_entity_country, le.country_code) as contract_owning_legal_entity_country,

        -- Numerics
        -- Booleans

        -- Dates
        uc.effective_from::date as effective_from,
        uc.effective_to::date as effective_to

        -- Timestamps

    from unioned_contracts as uc
        left join {{ ref('stg_deel_public__legal_entities') }} as le
            on uc.contract_owning_legal_entity_id = le.legal_entity_id
)

select *
from final
