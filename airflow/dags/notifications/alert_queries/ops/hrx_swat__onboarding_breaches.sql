with country_assignments as (
    select
        country_code,
        admin_profile_id,
        assigned_user_id,
        assigned_full_name
    from
        analytics.ops.dim_country_assignments
    where
        assigned_role = 'Country Owner'
),

base as (
    select
        eor_contracts_base.admin_dash_link,
        eor_contracts_base.created_at,
        eor_contracts_base.raw_start_date as start_date,
        eor_contracts_base.onboarding_onboarding_ea_general_status,
        country.assigned_full_name,
        '<@' || employees.slack_user_id || '> ' as slack_user_id,
        '<@' || manager.slack_user_id || '> ' as manager_slack_user_id
    from
        analytics.eor.dim_eor_contracts as eor_contracts_base

        left join country_assignments as country
            on eor_contracts_base.eor_country_code = country.country_code

        left join transformation.core.int_deel_employees as employees
            on country.assigned_user_id = employees.deel_user_id

        left join transformation.core.int_deel_employees as manager
            on employees.manager_engage_org_profile_id = manager.engage_org_profile_id

    where
        eor_contracts_base.status not in ('cancelled', 'user_cancelled')
        and eor_contracts_base.eor_type in ('affiliate', 'deel')
        and not eor_contracts_base.is_internal
        and eor_contracts_base.onboarding_current_step = 'Onboarding'
        and eor_contracts_base.onboarding_duration_business_hours_since_oldest_event_actionable_by_deel >= 24
        and eor_contracts_base.onboarding_is_actionable_by_deel
        and not eor_contracts_base.is_probable_fake_quote
        and (eor_contracts_base.termination_status != 'COMPLETED' or eor_contracts_base.termination_status is null)
)

select
    'Hi ' || coalesce(slack_user_id, '') || ',
    cc. ' || coalesce(manager_slack_user_id, '') || '
     Heads up for this user regarding the following:
     - Heads up Type: Admin breach
     - Breach Description: Onboarding breach
     - Link to the case: ' || coalesce(admin_dash_link, '') || '
     Details:
     - Start date: ' || coalesce(date(start_date), '2000-01-01') || '
     - Onboarding EA general status: ' || coalesce(onboarding_onboarding_ea_general_status, '')
        as message
from base
