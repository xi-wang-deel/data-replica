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
        lower(old_contract_type) as old_contract_type,
        {{ generate_contract_type_main('old_contract_type') }} as old_contract_type_main,
        lower(new_contract_type) as new_contract_type,
        {{ generate_contract_type_main('new_contract_type') }} as new_contract_type_main,
        status as transition_status,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_transitions', 'contract_transitions') }}
    where
        _fivetran_deleted = false
        and id != '5e99029b-a2f8-4283-bbb2-a4d0c7961779' -- TODO: temp fix until dev fix is in place
)

select *
from final
