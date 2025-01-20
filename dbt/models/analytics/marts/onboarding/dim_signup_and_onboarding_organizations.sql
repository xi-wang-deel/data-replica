-- dim_signup_and_onboarding_organizations.sql
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    unique_key = 'organization_id',
    tags = ['hourly', 'product', 'onboarding']
) }}

with final as (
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
        po.has_contact_support
    from
        {{ ref('int_organization_onboarding_pivoted') }} as onb
        left join {{ ref('int_organization_perfect_onboarding') }} as po
            on onb.organization_id = po.organization_id
)

select *
from final
