--  int_contract_transitions.sql

{{
  config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly']
  )
}}

with contracts as (
    select
        c.*,
        org.organization_id,
        shield_contracts.contract_id is not null as is_shielded
    from {{ ref('stg_deel_public__contract') }} as c
        left join {{ ref('stg_deel_public__teams') }} as teams
            on c.team_id = teams.team_id
        left join {{ ref('stg_deel_public__organizations') }} as org
            on teams.organization_id = org.organization_id
        left join {{ ref('stg_deel_public__shield_contracts') }} as shield_contracts
            on c.contract_id = shield_contracts.contract_id
        left join {{ ref('stg_deel_public__shield_agreements') }} as shield_agreements
            on shield_contracts.shield_agreement_datum_id = shield_agreements.shield_agreement_id
    where c.hris_profile_id is not null
),

final as (
    select

        -- IDs
        ct.contract_transition_id,
        ct.mass_contract_transition_id,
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

        -- Booleans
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
        left join contracts as c_old
            on ct.old_contract_oid = c_old.contract_oid
        left join contracts as c_new
            on ct.new_contract_oid = c_new.contract_oid

)

select *
from final
