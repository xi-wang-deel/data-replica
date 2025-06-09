-- rpt_payroll_okrs_incorrect_profiles_created.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'contract_oid',
    tags = ['daily']
) }}

with deleted_hris_contracts_linked_to_pc as (
    select
        cs.created_at as contract_created_at,
        cs.contract_oid,
        true as is_contract_deleted,
        cs.deleted_at as contract_deleted_at,
        cs.client_legal_entity_id
    from {{ ref('contract_snapshot') }} as cs
        inner join {{ ref('dim_gp_entities') }} as gpe
            on cs.client_legal_entity_id = gpe.payroll_legal_entity_id
    where
        cs.deleted_at is not null -- contract with last record being deleted
        and cs.dbt_valid_to is null -- to get last record for that contract
        and cs.contract_type = 'hris_direct_employee'
        and gpe.is_soft_gp_enabled = true
),

hris_contracts_linked_to_pc as (
    select
        c.created_at as contract_created_at,
        c.contract_oid,
        false as is_contract_deleted,
        null as contract_deleted_at,
        c.client_legal_entity_id
    from {{ ref('dim_contracts') }} as c
        inner join {{ ref('dim_gp_entities') }} as gpe
            on c.client_legal_entity_id = gpe.payroll_legal_entity_id
    where
        c.contract_type_main = 'hris'
        and c.is_likely_fake_contract = 'No'
        and gpe.is_soft_gp_enabled = true
),

union_hris_contracts_linked_to_pc_entities as (
    select *
    from deleted_hris_contracts_linked_to_pc
    union
    select *
    from hris_contracts_linked_to_pc
),

final as (
    select
    -- IDs
        contract_oid,
        client_legal_entity_id,

        -- Strings

        -- Numerics

        -- Booleans
        is_contract_deleted,
        -- Dates

        -- Timestamps
        contract_created_at,
        contract_deleted_at

    from union_hris_contracts_linked_to_pc_entities
)

select *
from final
