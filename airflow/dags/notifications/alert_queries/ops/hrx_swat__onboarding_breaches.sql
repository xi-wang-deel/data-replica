with country_assignments as (
    select
        country_code,
        admin_profile_id,
        assigned_user_id,
        assigned_full_name
    from
        analytics.dbt_ops.dim_country_assignments
    where
        assigned_role = 'Country Owner'
)
select
    eor_contracts_base.contract_admin_dash_link,
    eor_contracts_base.created_at,
    eor_contracts_base.raw_start_date as start_date,
    eor_contracts_base.onboarding_onboarding_ea_general_status,
    country.assigned_full_name,
    employees.slack_user_id
from
    analytics.dbt_eor.dim_eor_contracts as eor_contracts_base
left join country_assignments as country
    on eor_contracts_base.eor_country_code = country.country_code
left join transformation.core.int_deel_employees as employees
    on country.assigned_user_id = employees.deel_user_id
where
    eor_contracts_base.status not in ('cancelled', 'user_cancelled')
    and eor_contracts_base.eor_type in ('affiliate', 'deel')
    and not eor_contracts_base.is_internal
    and eor_contracts_base.onboarding_current_step = 'Onboarding'
    and eor_contracts_base.onboarding_duration_business_hours_since_oldest_event_actionable_by_deel >= 24
    and eor_contracts_base.onboarding_is_actionable_by_deel
    and not eor_contracts_base.is_probable_fake_quote
    and (eor_contracts_base.termination_status != 'COMPLETED' or eor_contracts_base.termination_status is null)