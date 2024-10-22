-- int_equities_with_contracts

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['daily'],
    enabled = false
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['e.equity_id', 'i.contract_id']) }} as unique_key,
        e.equity_id,
        e.hris_profile_id,
        i.client_profile_id,
        e.organization_id,
        i.contract_id,
        i.contract_oid,

        -- Strings
        i.contract_type_group,
        i.contract_type_main,
        i.status,
        eor.employment_country as eor_employment_country,

        -- Booleans
        i.is_active_now as is_contract_active,
        i.is_shielded,

        -- Timestamps
        e.created_at as equity_created_at,
        i.effective_date,
        i.invitation_date as ic_contractor_invited_at,
        i.ic_client_invited_at,
        i.activated_at,
        i.deactivated_at

    from {{ ref('int_equities') }} as e
        left join {{ ref('int_contracts') }} as i
            on e.hris_profile_id = i.hris_profile_id
        left join {{ ref('int_eor_contracts') }} as eor
            on i.contract_id = eor.contract_id
    -- removing the duplicate rows for eor contracts (hris profile id is both attached to employee and eor contract)
    where i.contract_type != 'employee'
)

select *
from final
