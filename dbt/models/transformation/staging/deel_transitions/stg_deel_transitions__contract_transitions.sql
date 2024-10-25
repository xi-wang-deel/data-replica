-- stg_deel_transitions__contract_transitions.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_transitions',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as contract_transition_id,
        old_contract_oid,
        new_contract_oid,

        -- Strings
        old_contract_type as old_contract_type,
        case
            when old_contract_type in ('PAY_AS_YOU_GO_TIME_BASED', 'PAYG_TASKS', 'ONGOING_TIME_BASED', 'PAYG_MILESTONES') then 'ic'
            when old_contract_type = 'EOR' then 'eor'
            when old_contract_type = 'HRIS_DIRECT_EMPLOYEE' then 'hris'
            when old_contract_type = 'GLOBAL_PAYROLL' then 'gp'
            when old_contract_type = 'PEO' then 'peo'
        end as old_contract_type_main,
        new_contract_type,
        case
            when new_contract_type in ('PAY_AS_YOU_GO_TIME_BASED', 'PAYG_TASKS', 'ONGOING_TIME_BASED', 'PAYG_MILESTONES') then 'ic'
            when new_contract_type = 'EOR' then 'eor'
            when new_contract_type = 'HRIS_DIRECT_EMPLOYEE' then 'hris'
            when new_contract_type = 'GLOBAL_PAYROLL' then 'gp'
            when new_contract_type = 'PEO' then 'peo'
        end as new_contract_type_main,
        status as transition_status,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_transitions', 'contract_transitions') }}
    where _fivetran_deleted = false
)

select *
from final
