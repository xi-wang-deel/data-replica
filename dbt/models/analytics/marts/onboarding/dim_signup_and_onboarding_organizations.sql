-- dim_signup_and_onboarding_organizations.sql
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    unique_key = 'organization_id',
    tags = ['hourly', 'product', 'onboarding']
) }}

with ab_test as (
-- this cte will be deleted with the seed file once the AB test has concluded
    select
        organization_id,
        group_name
    from {{ ref('activation_emails_ab_test') }}
),

final as ( --keeping old columns to assist with troubleshooting with devs, onboarding team will remove them
    select
        dso.organization_id,
        dso.profile_type,

        -- timestamps
        dso.organization_created_at,
        dso.step_basic_add_people_title_step_at as add_your_people_step_at,

        -- dso.select_a_time_off_policy_step_at,
        dso.step_deel_hr_setup_time_off_title_step_at,

        --dso.create_client_account_step_at,
        dso.step_basic_create_client_account_title_step_at,

        --dso.deel_hr_completed_at,
        dso.product_hris_completed_at,

        --dso.earliest_deel_hr_step_completed_at,
        dso.earliest_product_hris_step_completed_at,

        --dso.earliest_set_up_basics_step_completed_at,
        dso.earliest_product_setup_basic_step_completed_at,

        dso.first_personal_details_completed_step_at,
        dso.first_profile_completed_step_at,
        dso.first_team_created_step_at,
        dso.first_user_verified_step_at,
        dso.connect_integrations_step_at,

        --dso.provide_your_company_details_step_at,
        dso.step_basic_company_details_title_step_at,

        --dso.set_up_a_payment_method_step_at,
        dso.step_basic_setup_payment_title_step_at,

        dso.product_setup_basic_completed_at as onboarding_completed_at,
        dso.set_your_org_structure_step_at,
        dso.first_paid_invoice_at,
        -- booleans
        ab.group_name as activation_email_test_group,
        ab.group_name is not null as is_activation_email_ab_test,
        dso.is_onboarded_using_new_framework,
        dso.is_deel_hr_onboarded_using_new_framework,

        --dso.is_add_your_people_step_completed,
        dso.is_step_basic_add_people_title_step_completed,

        --dso.is_select_a_time_off_policy_step_completed,
        dso.is_step_deel_hr_setup_time_off_title_step_completed,

        --dso.is_create_client_account_step_completed,
        dso.is_step_basic_create_client_account_title_step_completed,

        --dso.is_deel_hr_completed,
        dso.is_product_hris_completed,

        dso.is_first_personal_details_completed_step_completed,
        dso.is_first_profile_completed_step_completed,
        dso.is_first_team_created_step_completed,
        dso.is_first_user_verified_step_completed,
        dso.is_connect_integrations_step_completed,

        --dso.is_provide_your_company_details_step_completed,
        dso.is_step_basic_company_details_title_step_completed,

        --dso.is_set_up_a_payment_method_step_completed,
        dso.is_step_basic_setup_payment_title_step_completed,

        --dso.is_set_up_basics_completed as is_onboarding_completed,
        dso.is_product_setup_basic_completed as is_onboarding_completed,

        dso.is_set_your_org_structure_step_completed,

        --datediff(minute, dso.earliest_set_up_basics_step_completed_at, dso.product_setup_basic_completed_at) as minutes_in_onboarding,
        datediff(minute, dso.earliest_product_setup_basic_step_completed_at, dso.product_setup_basic_completed_at) as minutes_in_onboarding,

        --datediff(minute, dso.earliest_deel_hr_step_completed_at, dso.deel_hr_completed_at) as minutes_in_deel_hr,
        datediff(minute, dso.earliest_product_hris_step_completed_at, dso.product_hris_completed_at) as minutes_in_deel_hr,

        datediff(day, dso.first_paid_invoice_at, dso.product_setup_basic_completed_at) <= 30 as is_activated_30days_after_onboarding,
        datediff(day, dso.first_paid_invoice_at, dso.product_setup_basic_completed_at) <= 60 as is_activated_60days_after_onboarding
    from
        {{ ref('int_organization_onboarding_pivoted') }} as dso
        left join ab_test as ab
            on dso.organization_id = ab.organization_id
)

select * from final
