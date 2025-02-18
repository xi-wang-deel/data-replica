--alert_deel_hr_time_off_approval_issue.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with dim_organization as (
    select *
    from {{ ref('dim_organization') }}
    where
        (
            total_contracts_ever > 0
            or account_id is not null
            or is_deel_it_enabled
        )
        and legal_company_name_clean != 'Deel Inc'
        and is_fake_org = false
        and total_contracts_ever >= 1
        and (name not in ('Deel', 'deel', 'Dora') or name is null)
        and deel_hr_enabled = true
        and csm_email is not null
        and csm_email != 'success@deel.com'
),

filtered_deel_hr as (
    select *
    from {{ ref('deel_hr_activation') }}
    where
        current_active_workers > 0
        and aha_date is null
        and setup_date is not null
        and setup_date >= dateadd(month, -6, date_trunc('month', current_date()))
        and count_feature_actions_performed_last_28d >= 1
        and first_time_off_request_date = dateadd(day, -3, current_date())
        and has_created_timeoff_request = 1
),

slack_users as (
    select
        slack_user_id,
        profile_email
    from {{ ref('stg_slack_deel__users') }}
),

aggregated_data as (
    select
        dim_organization.name as dim_organization_company_name,
        csm_slack_user.slack_user_id as csm_slack_user_id,
        coalesce(dim_organization.name, 'Org Name not-provided') as organization_company_name,
        'https://admin.deel.network/organizations/' || dim_organization.organization_id || '/overview' as org_admin_link,
        'https://wiki.deel.network/i/12389' as internal_sop,
        'https://help.letsdeel.com/hc/en-gb/articles/20466554214033-How-to-Manage-Direct-Employee-Time-Off-Requests' as external_faq
    from filtered_deel_hr
        inner join dim_organization
            on filtered_deel_hr.organization_id = dim_organization.organization_id
        left join slack_users as csm_slack_user
            on dim_organization.csm_email = csm_slack_user.profile_email
)

select
    ':palm_tree: <@' || csm_slack_user_id || '>, '
    || '<' || org_admin_link || '|' || organization_company_name || '> has time off requests pending approval for 3 days. Please:\n\n'

    || '>1. *Check if time off request is still pending to be approved* (<' || internal_sop || '|Internal SOP>)\n'
    || '>2. *Reach out to the client* offering help (<' || external_faq || '|External FAQ>)\n'
    || '>3. *Reply to this thread* with insights on client response and feedback for product\n'
    || '>CC: <@U06M0PCN8HX>' as message
from aggregated_data
