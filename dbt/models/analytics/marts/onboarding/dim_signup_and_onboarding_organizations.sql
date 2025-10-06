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
    from {{ ref('int_salesforce_accounts_daily') }}
    where account_owner_id is not null
    group by all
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
                acc.first_prospect_created_at < coalesce(piv.setup_basic_completed_at, current_date)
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
                fa.first_account_date < coalesce(piv.setup_basic_completed_at, current_date)
),

product_activations as (
    select * from {{ ref('int_organization_product_activations') }}
),

revenue_agg as (
    select
        rev.organization_id,
        sum(case when rev.revenue_date <= dateadd(day, 30, onb.setup_basic_completed_at::date) then rev.revenue_in_usd end)
            as total_revenue_30days_after_onboarding,
        sum(case when rev.revenue_date <= dateadd(day, 90, onb.setup_basic_completed_at::date) then rev.revenue_in_usd end)
            as total_revenue_90days_after_onboarding,
        sum(case when rev.revenue_date <= dateadd(day, 180, onb.setup_basic_completed_at::date) then rev.revenue_in_usd end)
            as total_revenue_180days_after_onboarding
    from {{ ref('fact_revenues_base') }} as rev
        inner join {{ ref('int_organization_onboarding_pivoted') }} as onb
            on rev.organization_id = onb.organization_id
    where
        onb.setup_basic_completed_at is not null
        and rev.revenue_date >= onb.setup_basic_completed_at::date
    group by
        all
),

jira_agg as (
    select
        onb.organization_id,
        count(
            distinct case
                when jira.created_at < onb.setup_basic_completed_at then jira.issue_id
            end
        ) as bugs_before_onboarding_completed,
        count(
            distinct case
                when
                    jira.created_at >= onb.setup_basic_completed_at and jira.created_at <= dateadd(day, 30, onb.setup_basic_completed_at)
                    then jira.issue_id
            end
        ) as bugs_30days_after_onboarding,
        count(
            distinct case
                when
                    jira.created_at >= onb.setup_basic_completed_at and jira.created_at <= dateadd(day, 90, onb.setup_basic_completed_at)
                    then jira.issue_id
            end
        ) as bugs_90days_after_onboarding,
        count(
            distinct case
                when
                    jira.created_at >= onb.setup_basic_completed_at and jira.created_at <= dateadd(day, 180, onb.setup_basic_completed_at)
                    then jira.issue_id
            end
        ) as bugs_180days_after_onboarding
    from {{ ref('fact_jira_issues') }} as jira
        inner join {{ ref('int_organization_onboarding_pivoted') }} as onb
            on jira.opsf_org_id::varchar = onb.organization_id::varchar
    where
        onb.setup_basic_completed_at is not null
        and jira.project_key = 'ENGESC' -- Filtering only for bugs here
    group by
        all
),

final as (
    select
        onb.organization_id,
        onb.organization_created_at,
        onb.profile_type,
        onb.signup_completed_at,
        onb.first_paid_invoice_at,

        -- Checklist completion timestamps
        onb.setup_basic_completed_at,
        onb.hris_activation_list_completed_at,
        onb.deel_ats_completed_at,

        -- Checklist completion flags
        onb.is_setup_basic_completed,
        onb.is_hris_activation_list_completed,
        onb.is_deel_ats_completed,

        -- Step completion timestamps
        onb.basic_create_client_account_step_at,
        onb.first_user_verified_step_at,
        onb.first_team_created_step_at,
        onb.basic_company_details_step_at,
        onb.first_profile_completed_step_at,
        onb.basic_add_people_step_at,
        onb.basic_setup_payment_step_at,
        onb.first_personal_details_completed_step_at,
        onb.basic_setup_time_off_step_at,
        onb.tell_us_about_your_organization_step_at,
        onb.hris_activation_setup_time_off_step_at,
        onb.hris_activation_invite_admins_step_at,
        onb.hris_activation_add_more_people_step_at,
        onb.hris_activation_create_workflow_step_at,
        onb.hris_activation_customize_worker_data_step_at,
        onb.hris_activation_create_documents_step_at,
        onb.hris_activation_create_custom_report_step_at,
        onb.hris_activation_setup_worker_relations_step_at,
        onb.hris_activation_create_custom_widget_step_at,
        onb.hris_activation_setup_accounting_integrations_step_at,
        onb.hris_activation_setup_approval_policies_step_at,
        onb.hris_activation_upload_logo_step_at,
        onb.hris_activation_send_invites_step_at,
        onb.hris_activation_add_direct_employees_step_at,
        onb.deel_ats_explore_ats_step_at,
        onb.deel_ats_set_up_admin_step_at,
        onb.deel_ats_grant_worker_access_step_at,

        -- Step completion flags
        onb.is_basic_create_client_account_step_completed,
        onb.is_first_user_verified_step_completed,
        onb.is_first_team_created_step_completed,
        onb.is_basic_company_details_step_completed,
        onb.is_first_profile_completed_step_completed,
        onb.is_basic_add_people_step_completed,
        onb.is_basic_setup_payment_step_completed,
        onb.is_first_personal_details_completed_step_completed,
        onb.is_basic_setup_time_off_step_completed,
        onb.is_tell_us_about_your_organization_step_completed,
        onb.is_hris_activation_setup_time_off_step_completed,
        onb.is_hris_activation_invite_admins_step_completed,
        onb.is_hris_activation_add_more_people_step_completed,
        onb.is_hris_activation_create_workflow_step_completed,
        onb.is_hris_activation_customize_worker_data_step_completed,
        onb.is_hris_activation_create_documents_step_completed,
        onb.is_hris_activation_create_custom_report_step_completed,
        onb.is_hris_activation_setup_worker_relations_step_completed,
        onb.is_hris_activation_create_custom_widget_step_completed,
        onb.is_hris_activation_setup_accounting_integrations_step_completed,
        onb.is_hris_activation_setup_approval_policies_step_completed,
        onb.is_hris_activation_upload_logo_step_completed,
        onb.is_hris_activation_send_invites_step_completed,
        onb.is_hris_activation_add_direct_employees_step_completed,
        onb.is_deel_ats_explore_ats_step_completed,
        onb.is_deel_ats_set_up_admin_step_completed,
        onb.is_deel_ats_grant_worker_access_step_completed,

        -- Calculated metrics from pivoted model
        onb.minutes_in_onboarding,
        onb.is_activated_30days_after_onboarding,
        onb.is_activated_60days_after_onboarding,
        onb.minutes_in_deel_ats,

        -- Columns from other models
        po.has_perfect_onboarding,
        po.has_support_ticket,
        po.has_bad_csat_review,
        po.has_risk,
        po.has_escalation,
        po.has_contact_support,

        -- The following fields are used to check if the organization onboarded with no prospects, no account_owner or both (self serve)
        sso.organization_id is null as is_no_prospect_onboarding,
        noa.organization_id is null as is_no_account_owner_onboarding,
        iff(sso.organization_id is null or noa.organization_id is null, true, false) as is_no_prospect_no_owner_onboarding,

        -- Interest in products at signup
        pi.interest_products,
        pi.interest_products in ('EMPLOYER_OF_RECORD', 'CONTRACTOR_MANAGEMENT') as is_eor_ic_onboarding,

        -- Product activations
        pa.first_deel_hr_activation_date,
        pa.first_ic_activation_date,
        pa.first_eor_activation_date,
        pa.first_gp_activation_date,
        pa.first_deel_engage_activation_date,
        pa.first_peo_activation_date,
        pa.first_benefits_activation_date,
        pa.first_mobility_activation_date,

        pa.activated_eor_contracts,
        pa.activated_ic_contracts,
        pa.activated_gp_contracts,
        pa.activated_peo_contracts,
        pa.activated_benefits_contracts,
        pa.activated_mobility_contracts,

        -- Revenue after onboarding
        rev.total_revenue_30days_after_onboarding,
        rev.total_revenue_90days_after_onboarding,
        rev.total_revenue_180days_after_onboarding,

        -- Jira issues before and after onboarding
        coalesce(ja.bugs_before_onboarding_completed, 0) as bugs_before_onboarding_completed,
        coalesce(ja.bugs_30days_after_onboarding, 0) as bugs_30days_after_onboarding,
        coalesce(ja.bugs_90days_after_onboarding, 0) as bugs_90days_after_onboarding,
        coalesce(ja.bugs_180days_after_onboarding, 0) as bugs_180days_after_onboarding

    from
        {{ ref('int_organization_onboarding_pivoted') }} as onb
        left join {{ ref('int_organization_perfect_onboarding') }} as po
            on onb.organization_id = po.organization_id
        left join {{ ref('stg_deel_public__organizations') }} as org
            on onb.organization_id = org.organization_id
        left join sales_signup_orgs as sso
            on onb.organization_id = sso.organization_id
        left join no_owner_accounts as noa
            on onb.organization_id = noa.organization_id
        left join {{ ref('int_organization_products_of_interest') }} as pi
            on onb.organization_id = pi.organization_id
        left join product_activations as pa
            on onb.organization_id = pa.organization_id
        left join revenue_agg as rev
            on onb.organization_id = rev.organization_id
        left join jira_agg as ja
            on onb.organization_id = ja.organization_id
)

select *
from final
