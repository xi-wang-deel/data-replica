--  int_contract_transitions.sql

{{
  config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- IDs
        ct.contract_transition_id,
        ct.old_contract_oid,
        c_old.contract_id as old_contract_id,
        c_old.organization_id as old_organization_id,
        c_old.hris_profile_id as old_hris_profile_id,
        ct.new_contract_oid,
        c_new.contract_id as new_contract_id,
        c_new.organization_id as new_organization_id,
        c_new.hris_profile_id as new_hris_profile_id,

        -- Strings
        ct.old_contract_type,
        ct.old_contract_type_main,
        ct.new_contract_type,
        ct.new_contract_type_main,
        ct.transition_status,

        -- Booelans
        c_old.is_shielded as is_old_contract_shielded,
        c_new.is_shielded as is_new_contract_shielded,

        -- Timestamps
        ct.created_at,
        ct.updated_at,
        c_old.activated_at as old_activated_at,
        c_old.deactivated_at as old_deactivated_at,
        c_new.activated_at as new_activated_at,
        c_new.deactivated_at as new_deactivated_at

    from {{ ref('stg_deel_transitions__contract_transitions') }} as ct
        left join {{ ref('int_contracts') }} as c_old
            on ct.old_contract_oid = c_old.contract_oid
        left join {{ ref('int_contracts') }} as c_new
            on ct.new_contract_oid = c_new.contract_oid

)

select *
from final
