-- dim_signup_and_onboarding_organizations.sql
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    unique_key = 'organization_id',
    tags = ['hourly', 'product', 'onboarding']
) }}

with account_prospects as (
    select
        account_id,
        least_ignore_nulls(lead_created_at, contact_created_at, opportunity_created_at) as first_prospect_created_at
    from {{ ref('int_salesforce_prospects') }}
),

first_account_assignation as (
    select
        account_id,
        min(partition_date) as first_account_date
    from {{ ref('int_salesforce_accounts_daily')}}
    where account_owner_id is not null
    group by 1
),

sales_signup_orgs as (
-- in this cte we get all the accounts that had a prospect attached to them before they finished onboarding
    select distinct bas.organization_id
    from
        account_prospects as acc
        inner join {{ ref('base_organization') }} as bas
            on acc.account_id = bas.account_id
        inner join {{ ref('int_organization_onboarding_pivoted') }} as piv
            on
                bas.organization_id = piv.organization_id
                and
                acc.first_prospect_created_at < piv.setup_basic_completed_at
),

no_owner_accounts as (
-- in this cte we get all the accounts that had an account owner before they finished onboarding
    select distinct bas.organization_id
    from
        first_account_assignation as fa
    inner join {{ ref('base_organization') }} as bas
            on fa.account_id = bas.account_id
        inner join {{ ref('int_organization_onboarding_pivoted') }} as piv
            on
                bas.organization_id = piv.organization_id
                and
                fa.first_account_date < piv.setup_basic_completed_at
),

final as (
    select
        onb.organization_id,
        onb.organization_created_at,
        onb.profile_type,
        onb.signup_completed_at,
        onb.first_paid_invoice_at,
        onb.setup_basic_completed_at,
        onb.hris_completed_at,
        onb.hris_activation_list_completed_at,
        onb.is_setup_basic_completed,
        onb.is_hris_completed,
        onb.is_hris_activation_list_completed,
        onb.basic_create_client_account_step_at,
        onb.first_user_verified_step_at,
        onb.first_team_created_step_at,
        onb.basic_company_details_step_at,
        onb.first_profile_completed_step_at,
        onb.basic_add_people_step_at,
        onb.deel_hr_setup_time_off_step_at,
        onb.basic_setup_payment_step_at,
        onb.deel_hr_add_people_step_at,
        onb.first_personal_details_completed_step_at,
        onb.hris_activation_setup_time_off_step_at,
        onb.hris_activation_add_more_people_step_at,
        onb.hris_activation_create_workflow_step_at,
        onb.hris_activation_customize_worker_data_step_at,
        onb.is_basic_create_client_account_step_completed,
        onb.is_first_user_verified_step_completed,
        onb.is_first_team_created_step_completed,
        onb.is_basic_company_details_step_completed,
        onb.is_first_profile_completed_step_completed,
        onb.is_basic_add_people_step_completed,
        onb.is_deel_hr_setup_time_off_step_completed,
        onb.is_basic_setup_payment_step_completed,
        onb.is_deel_hr_add_people_step_completed,
        onb.is_first_personal_details_completed_step_completed,
        onb.is_hris_activation_setup_time_off_step_completed,
        onb.is_hris_activation_add_more_people_step_completed,
        onb.is_hris_activation_create_workflow_step_completed,
        onb.is_hris_activation_customize_worker_data_step_completed,
        onb.minutes_in_onboarding,
        onb.minutes_in_deel_hr,
        onb.is_activated_30days_after_onboarding,
        onb.is_activated_60days_after_onboarding,
        po.has_perfect_onboarding,
        po.has_support_ticket,
        po.has_bad_csat_review,
        po.has_risk,
        po.has_escalation,
        po.has_contact_support,

        -- the following fields are used to check if the organization onboarded with no prospects, no account_owner or both (self serve)
        sso.organization_id is null as is_no_prospect_onboarding,
        noa.organization_id is null as is_no_account_owner_onboarding,
        iff(sso.organization_id is null or noa.organization_id is null, true, false) as is_no_prospect_no_owner_onboarding

    from
        {{ ref('int_organization_onboarding_pivoted') }} as onb
        left join {{ ref('int_organization_perfect_onboarding') }} as po
            on onb.organization_id = po.organization_id
        left join sales_signup_orgs as sso
            on onb.organization_id = sso.organization_id
        left join no_owner_accounts as noa
            on onb.organization_id = noa.organization_id
)

select *
from final
