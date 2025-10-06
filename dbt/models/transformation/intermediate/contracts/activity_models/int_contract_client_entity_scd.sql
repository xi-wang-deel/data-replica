-- int_contract_client_entity_scd.sql

{{ config(
    materialized = 'table',
    schema = 'contracts',
    unique_key = 'unique_key',
    tags = ['daily']
) }}

with contract_snapshot as (
    -- snapshot with workers contract id and data change in client_legal_entity_id
    -- for IC SHIELD the client_legal_entity_id should be the entity from msa_contract_id. Transformation downstream to get it
    select
        cs.contract_id,
        cs.contract_oid,
        c.contract_type,
        c.contract_type_main,
        cs.client_legal_entity_id,
        cs.dbt_valid_from::timestamp_tz as effective_from,
        iff(c.contract_type_main = 'ic' and shield_contracts.contract_id is not null, true, false) as is_ic_shield_contract
    from {{ ref('contract_snapshot') }} as cs
        inner join {{ ref('stg_deel_public__contract') }} as c
            on cs.contract_id = c.contract_id
        left join {{ ref('stg_deel_public__shield_contracts') }} as shield_contracts
            on cs.contract_id = shield_contracts.contract_id
    where
        -- non deleted records only
        cs.deleted_at is null
        and cs._fivetran_deleted = false
        -- only contracts with entity id
        and cs.client_legal_entity_id is not null
),

ic_shield_contracts_snapshot as (
    -- separating IC shield from non shield to get SCD for the right client_legal_entity_id
    -- select distinct to ignore data change in client_legal_entity_id since this field should come from MSA shield logic
    -- and there are IC SHIELD contracts with 2+ client_legal_entity_id in snapshot, eg contract_id = '350964'
    select distinct * exclude (is_ic_shield_contract, client_legal_entity_id, effective_from)
    from contract_snapshot
    where is_ic_shield_contract
),

non_ic_shield_contracts_snapshot as (
    select * exclude is_ic_shield_contract
    -- separating IC shield from non shield to get SCD for the right client_legal_entity_id
    from contract_snapshot
    where is_ic_shield_contract = false
),

/* START of SCD data modeling for IC SHIELD contracts */

lag_ic_shield_entity as (
    select
        /*  Contract could have multiples entities and even return in to a past entity in recent records, eg contract id = 350964
            Contract id 350964 has entity 20264 from 2022-02-28 to 2022-04-20, then entity id 886 for a period then return to entity id 20264
            The lag function is to identify when the client entity ID changes
         */
        ics.contract_id,
        msa.msa_contract_id,
        cs.client_legal_entity_id,
        cs.effective_from,
        lag(cs.client_legal_entity_id) over (partition by ics.contract_id order by cs.effective_from asc) as lag_client_legal_entity_id
    from ic_shield_contracts_snapshot as ics -- to get the worker contract ID and their contract type
        inner join {{ ref('int_contract_msa') }} as msa -- join to get the contract ID of the MSA contract
            on ics.contract_id = msa.contract_id
        inner join contract_snapshot as cs -- join with snapshot again to get the client entity id of the MSA
            on msa.msa_contract_id = cs.contract_id
),

changed_ic_shield_entity as (
    -- getting only records where the contract changed the client_legal_entity_id
    -- effective_from date of the lead entity will be the effective_to date of the record
    select * exclude (lag_client_legal_entity_id)
    from lag_ic_shield_entity
    where
        client_legal_entity_id != lag_client_legal_entity_id
        or lag_client_legal_entity_id is null
),

ic_shield_entity_scd as (
    select
    -- the last (active) records will have effective_from = null. Coalescing to have a date in future
        *,
        coalesce(lead(effective_from) over (partition by contract_id order by effective_from asc) - interval '1 day', '2999-01-01') as effective_to
    from changed_ic_shield_entity
),

/* END of SCD data modeling for IC SHIELD contracts */

/* START of SCD data modeling for non IC SHIELD contracts */

lag_non_ic_shield_entity as (
    select
    -- rank to get client_legal_entity_id of the worker contract id over time
        cs.contract_id,
        cs.contract_oid,
        cs.contract_type,
        cs.contract_type_main,
        cs.client_legal_entity_id,
        cs.effective_from,
        lag(cs.client_legal_entity_id) over (partition by cs.contract_id order by cs.effective_from asc) as lag_client_legal_entity_id
    from non_ic_shield_contracts_snapshot as cs
),

changed_non_ic_shield_entity as (
    -- getting only records where the contract changed the client_legal_entity_id
    -- effective_from date of the lead entity will be the effective_to date of the record
    select * exclude (lag_client_legal_entity_id)
    from lag_non_ic_shield_entity
    where
        client_legal_entity_id != lag_client_legal_entity_id
        or lag_client_legal_entity_id is null
),

non_ic_shield_entity_scd as (
    select
        -- the last (active) records will have effective_from = null. Coalescing to have a date in future
        *,
        coalesce(lead(effective_from) over (partition by contract_id order by effective_from asc) - interval '1 day', '2999-01-01') as effective_to
    from changed_non_ic_shield_entity
),

/* END of SCD data modeling for non IC SHIELD contracts */

ic_shield_contracts as (
    select
        cs.contract_id,
        cs.contract_oid,
        cs.contract_type,
        cs.contract_type_main,
        scd.client_legal_entity_id,
        scd.effective_from,
        scd.effective_to
    from ic_shield_contracts_snapshot as cs
        inner join ic_shield_entity_scd as scd
            on cs.contract_id = scd.contract_id
),

non_ic_shield_contracts as (
    select
    -- just a select from non_ic_shield_entity_scd to keep the structure similar to IC SHIELD final cte before doing a union all
        contract_id,
        contract_oid,
        contract_type,
        contract_type_main,
        client_legal_entity_id,
        effective_from,
        effective_to
    from non_ic_shield_entity_scd
),

unioned_contracts as (
    select * from non_ic_shield_contracts
    union all
    select * from ic_shield_contracts
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['uc.contract_id', 'uc.client_legal_entity_id', 'uc.effective_from']) }} as unique_key,
        uc.contract_id,
        uc.contract_oid,
        uc.client_legal_entity_id,

        -- Strings
        uc.contract_type,
        uc.contract_type_main,
        le.name as client_legal_entity_name,
        le.country_code as client_legal_entity_country,

        -- Numerics
        -- Booleans

        -- Dates
        uc.effective_from::date as effective_from,
        uc.effective_to::date as effective_to
        -- Timestamps

    from unioned_contracts as uc
        left join {{ ref('stg_deel_public__legal_entities') }} as le
            on uc.client_legal_entity_id = le.legal_entity_id
)

select *
from final
