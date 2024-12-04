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
        eor_contracts_base.termination_termination_id as termination_id,
        eor_contracts_base.contract_oid,
        eor_contracts_base.admin_dash_link,
        country.name as country_name,
        eor_contracts_base.termination_updated_at,
        eor_contracts_base.termination_type,
        eor_contracts_base.termination_active_termination_step,
        eor_contracts_base.termination_employee_experience_processing_time_hours as processing_time,
        admin_profile.admin_profile_full_name,
        '<@' || admin_profile.slack_user_id || '> ' as slack_user_id,
        '<@' || admin_profile.manager_slack_user_id || '> ' as manager_slack_user_id
    from
        analytics.eor.dim_eor_contracts as eor_contracts_base
        left join analytics.core.dim_contracts as contract
            on eor_contracts_base.contract_id = contract.contract_id
        left join analytics.utils.dim_country as country
            on eor_contracts_base.eor_country_code = country.alpha_2
        left join admin_profile
            on eor_contracts_base.eor_contract_id = admin_profile.eor_contract_id
    where
        eor_contracts_base.status not in ('cancelled', 'user_cancelled')
        and eor_contracts_base.eor_type in ('affiliate', 'deel')
        and not eor_contracts_base.is_internal
        and eor_contracts_base.termination_type in ('RESIGNATION', 'TERMINATION')
        and eor_contracts_base.termination_status in ('AWAITING_PROCESSING', 'AWAITING_TRIAGE', 'PROCESSING')
        and eor_contracts_base.termination_active_termination_step in (
            'Documents step',
            'EX review step',
            'End details step',
            'Offboarding payments step',
            'Request step',
            'Resignation step',
            'Unenrollment step'
        )
        and eor_contracts_base.termination_is_resignation_ex_duration_sla_breached
        and not eor_contracts_base.is_probable_fake_quote
        and contract.status in ('in_progress', 'processing_payment')
)

select
    'Hi ' || coalesce(slack_user_id, '') || ',
    cc. ' || coalesce(manager_slack_user_id, '') || '
     Heads up for this user regarding the following:
     - Heads up Type: Admin breach
     - Breach Description: Offboarding breach
     - Link to the case: ' || coalesce(admin_dash_link, '') || '
     Details:
     - Country: ' || coalesce(country_name, '') || '
     - Termination type: ' || coalesce(termination_type, '') || '
     - Termination Step: ' || coalesce(termination_active_termination_step, '') || '
     - Processing Time: ' || coalesce(processing_time::number, 0) || ' hours'
        as message
from base
