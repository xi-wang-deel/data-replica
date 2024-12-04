with admin_profile as (
    select
        e.eor_contract_id,
        e.admin_profile_id,
        a.admin_profile_full_name,
        emp.slack_user_id,
        manager.slack_user_id as manager_slack_user_id
    from
        transformation.stg_deel_public.stg_deel_public__admin_profile_eor_contracts as e
        left join transformation.stg_deel_public.stg_deel_public__admin_profile as a
            on e.admin_profile_id = a.admin_profile_id
        left join transformation.core.int_deel_employees as emp
            on a.user_id = emp.deel_user_id
        left join transformation.core.int_deel_employees as manager
            on emp.manager_engage_org_profile_id = manager.engage_org_profile_id
),

base as (
    select
        eor_contracts_base.admin_dash_link,
        eor_contracts_base.contract_oid,
        eor_contracts_base.onboarding_active_duration_business_hours_since_oldest_event_actionable_by_deel,
        country.name as country_name,
        admin_profile.admin_profile_full_name,
        '<@' || admin_profile.slack_user_id || '> ' as slack_user_id,
        '<@' || admin_profile.manager_slack_user_id || '> ' as manager_slack_user_id
    from
        analytics.eor.dim_eor_contracts as eor_contracts_base

        left join analytics.utils.dim_country as country
            on eor_contracts_base.eor_country_code = country.alpha_2

        left join admin_profile
            on eor_contracts_base.eor_contract_id = admin_profile.eor_contract_id

    where
        eor_contracts_base.status not in ('cancelled', 'user_cancelled')
        and eor_contracts_base.eor_type in ('affiliate', 'deel')
        and not eor_contracts_base.is_internal
        and eor_contracts_base.onboarding_current_step = 'Active'
        and eor_contracts_base.onboarding_active_duration_business_hours_since_oldest_event_actionable_by_deel > 24
        and eor_contracts_base.onboarding_is_active_actionable_by_deel
        and not eor_contracts_base.is_probable_fake_quote
        and (eor_contracts_base.termination_status != 'COMPLETED' or eor_contracts_base.termination_status is null)
)

select
    'Hi ' || coalesce(slack_user_id, '') || ',
    cc. ' || coalesce(manager_slack_user_id, '') || '
     Heads up for this user regarding the following:
     - Heads up Type: Admin breach
     - Breach Description: Change request
     - Link to the case: ' || coalesce(admin_dash_link, '') || '
     Details:
     - Country: ' || coalesce(country_name, '') || '
     - Hours since oldest event actionable by Deel: ' || coalesce(onboarding_active_duration_business_hours_since_oldest_event_actionable_by_deel::number, 0) || ' hours'
        as message
from base
