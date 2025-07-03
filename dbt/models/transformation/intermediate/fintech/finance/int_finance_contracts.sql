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
        team_id,
        client_legal_entity_id,
        contract_type,
        contract_type_main,
        status,
        false as is_contract_deleted
    from {{ ref('int_contracts') }}

    union all

    select
        contract_id,
        contract_oid,
        null as eor_contract_id,
        team_id,
        client_legal_entity_id,
        contract_type,
        contract_type_main,
        status,
        true as is_contract_deleted
    from {{ ref('stg_deel_public__deleted_contracts') }}
),

final as ( /* product per contract */
    select
        -- IDs
        ic.contract_id,
        ic.contract_oid,
        ic.eor_contract_id,
        ic.team_id,
        ic.client_legal_entity_id,
        -- Strings
        ic.contract_type,
        ic.contract_type_main,
        case
            when ic.contract_type in ('eor', 'eor_management_fee', 'eor_one_off_management_fee') then 'eor'
            when ic.contract_type in ('ongoing_time_based', 'pay_as_you_go_time_based', 'payg_milestones', 'payg_tasks') then 'ic'
            when ic.contract_type in ('gp_client_agreement', 'global_payroll') then 'gp'
            else 'others'
        end as contract_aggregation, /* definition from revenue dashboard */
        ic.status,
        ec.eor_type,
        -- Booleans
        contract_aggregation = 'ic' as is_contract_ic,
        ic.is_contract_deleted,
        -- Timestamps
        ec.exclusivity_end as eor_contracts_exclusivity_end
    from int_contracts as ic
        left join {{ ref('int_eor_contracts') }} as ec
            on ic.contract_id = ec.contract_id
    group by all
)

select *
from final