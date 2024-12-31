--int_revops_monthly_contracts.sql
{{ config(
    materialized = 'view',
    schema = 'sales',
    tags = ['hourly'],
    enabled = false
  )
}}

with contract_flags as (
    select
        contract_id,
        has_benefits,
        eor_has_work_visa as has_work_visa,
        has_mobility_management_fee_subscription,
        ic_is_premium_active,
        is_shielded,
        contract_type_main
    from {{ ref('int_contracts') }}
),

payable_contracts as (
    select distinct
        reporting_month,
        organization_id,
        contract_id,
        contract_type
    from {{ ref('int_contract_payable_monthly') }}
    where invoices_payable > 0
),

base_contracts as (--on fact_org_activity, we don't have contract info for premium and new active contracts, so we are bringing from fact_client_act
    select
        date_trunc('month', aca.date)::date as analysed_month,
        date_trunc('year', aca.date)::date as analysed_year,
        aca.organization_id,
        --new contracts
        count(
            case
                when
                    active_flags.ic_is_premium_active = true and date_trunc('month', aca.date) = date_trunc('month', aca.activated_at)
                    then aca.contract_id
            end
        ) as new_premium_contracts,
        count(
            case
                when aca.contract_type_main = 'eor' and date_trunc('month', aca.date) = date_trunc('month', aca.activated_at) then aca.contract_id
            end
        ) as new_eor_contracts,
        count(
            case
                when aca.contract_type_main = 'ic' and date_trunc('month', aca.date) = date_trunc('month', aca.activated_at) then aca.contract_id
            end
        ) as new_ic_contracts,
        count(
            case when aca.is_shielded and date_trunc('month', aca.date) = date_trunc('month', aca.activated_at) then aca.contract_id end
        ) as new_shield_contracts,
        count(
            case
                when aca.contract_type_main = 'gp' and date_trunc('month', aca.date) = date_trunc('month', aca.activated_at) then aca.contract_id
            end
        ) as new_gp_contracts,
        --active contracts
        count(case when aca.contract_type_main = 'gp' then aca.contract_id end) as active_gp_contracts,
        count(case when aca.contract_type_main = 'eor' then aca.contract_id end) as active_eor_contracts,
        count(case when aca.contract_type_main = 'ic' then aca.contract_id end) as active_ic_contracts,
        count(case when active_flags.is_shielded then aca.contract_id end) as active_shield_contracts,
        count(case when active_flags.ic_is_premium_active then aca.contract_id end) as active_premium_contracts,
        --payable contracts
        count(case when payable_flags.contract_type_main = 'eor' then pc.contract_id end) as payable_eor_contracts,
        count(case when payable_flags.contract_type_main = 'ic' then pc.contract_id end) as payable_ic_contracts,
        count(case when payable_flags.is_shielded = 'TRUE' then pc.contract_id end) as payable_shield_contracts,
        count(case when payable_flags.ic_is_premium_active = 'TRUE' then pc.contract_id end) as payable_premium_contracts

    from {{ ref('int_contract_activity_daily') }} as aca
        left join payable_contracts as pc
            on
                aca.contract_id = pc.contract_id
                and pc.reporting_month = date_trunc('month', aca.date)
        left join contract_flags as active_flags
            on aca.contract_id = active_flags.contract_id
        left join contract_flags as payable_flags
            on pc.contract_id = payable_flags.contract_id

    where
        (
            aca.is_month_last_day_or_now = 1
            or aca.is_month_last_day_or_now = 0
            and aca.date = current_date() - 1
        )
        and aca.is_active_on_date = true
        and aca.date < current_date()
    group by 1, 2, 3
)

select
    *,
    {{ dbt_utils.generate_surrogate_key(['analysed_month', 'organization_id']) }} as unique_key
from base_contracts
