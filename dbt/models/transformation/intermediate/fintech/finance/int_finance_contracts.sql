-- int_finance_contracts

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with int_contracts as ( /* union deleted contracts to capture contract_type*/
    select
        contract_id,
        contract_oid,
        eor_contract_id,
        organization_id,
        team_id,
        worker_profile_id,
        client_profile_id,
        client_legal_entity_id,
        contract_type,
        contract_type_main,
        name,
        status,
        is_active_now,
        false as is_contract_deleted,
        created_at,
        activated_at
    from {{ ref('int_contracts') }}

    union all

    select
        dc.contract_id,
        dc.contract_oid,
        null as eor_contract_id,
        coalesce(bt.organization_id, eo.organization_id) as organization_id,
        dc.team_id,
        coalesce(eor_contracts.employee_profile_id, dc.contractor_profile_id) as worker_profile_id,
        dc.client_profile_id,
        dc.client_legal_entity_id,
        dc.contract_type,
        dc.contract_type_main,
        dc.name,
        dc.status,
        null as is_active_now,
        true as is_contract_deleted,
        dc.created_at,
        dc.activated_at
    from {{ ref('stg_deel_public__deleted_contracts') }} as dc
        left join {{ ref('stg_deel_public__eor_contracts') }} as eor_contracts
            on dc.contract_id = eor_contracts.contract_id
        left join {{ ref('base_team') }} as bt
            on dc.team_id = bt.team_id
        left join {{ ref('int_eor_contract_org_referential') }} as eo
            on dc.contract_id = eo.employee_contract_id
    where
        not exists ( /*Remove contract_ids present in int_contracts*/
            select 1
            from {{ ref('int_contracts') }} as ic
            where dc.contract_id = ic.contract_id
        )
),

final as ( /* product per contract */
    select
        -- IDs
        ic.contract_id,
        ic.contract_oid,
        ic.eor_contract_id,
        ic.organization_id,
        ic.team_id,
        ic.worker_profile_id,
        ic.client_profile_id,
        ic.client_legal_entity_id,

        -- Strings
        ic.contract_type,
        ic.contract_type_main,
        case
            when sh.contract_id is not null then 'cor'
            when ic.contract_type_main is not null then ic.contract_type_main
            when ic.contract_id < 0 then 'fee'
            when ic.contract_type in ('gp_client_agreement') then 'gp'
            when ic.contract_type = 'shield_msa' then 'cor_fee'
            else 'others'
        end as contract_aggregation,
        ic.name,
        ic.status,
        ec.eor_type,

        -- Booleans
        contract_aggregation in ('ic', 'cor', 'cor_fee') as is_contract_ic,
        ic.is_contract_deleted,
        ic.is_active_now,

        -- Timestamps
        ic.created_at,
        ic.activated_at,
        ec.exclusivity_end as eor_contracts_exclusivity_end
    from int_contracts as ic
        left join {{ ref('int_eor_contracts') }} as ec
            on ic.contract_id = ec.contract_id
        left join {{ ref('stg_deel_public__shield_contracts') }} as sh
            on ic.contract_id = sh.contract_id
    group by all
)

select *
from final
