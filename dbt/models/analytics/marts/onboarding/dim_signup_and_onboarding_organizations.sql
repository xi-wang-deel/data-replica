-- dim_signup_and_onboarding_organizations.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    unique_key = 'organization_id',
    tags = ['hourly', 'product', 'onboarding']
) }}

with final as (
    select
        dso.organization_id,
        dso.profile_type,

        -- timestamps
        dso.organization_created_at,
        dso.add_your_people_step_at,
        dso.create_a_time_off_policy_step_at,
        dso.create_client_account_step_at,
        dso.deel_hr_completed_at,
        dso.earliest_deel_hr_step_completed_at,
        dso.earliest_set_up_basics_step_completed_at,
        dso.first_personal_details_completed_step_at,
        dso.first_profile_completed_step_at,
        dso.first_team_created_step_at,
        dso.first_user_verified_step_at,
        dso.link_your_services_step_at,
        dso.provide_your_company_details_step_at,
        dso.set_up_a_payment_method_step_at,
        dso.set_up_basics_completed_at as onboarding_completed_at,
        dso.set_your_org_structure_step_at,
        dso.first_paid_invoice_at,
        -- organizations which have an id ending in 50 or higher are onboarded using the new framework on June 24th, 2024, otherwise June 10th, 2024
        case
            when
                to_number(regexp_substr(to_varchar(dso.organization_id), '\\d{2}$')) < 50
                and dso.organization_created_at > '2024-06-10' then true
            when
                to_number(regexp_substr(to_varchar(dso.organization_id), '\\d{2}$')) >= 50
                and dso.organization_created_at > '2024-06-24' then true
            else false
        end as is_onboarded_using_new_framework,
        -- booleans
        dso.is_add_your_people_step_completed,
        dso.is_create_a_time_off_policy_step_completed,
        dso.is_create_client_account_step_completed,
        dso.is_deel_hr_completed,
        dso.is_first_personal_details_completed_step_completed,
        dso.is_first_profile_completed_step_completed,
        dso.is_first_team_created_step_completed,
        dso.is_first_user_verified_step_completed,
        dso.is_link_your_services_step_completed,
        dso.is_provide_your_company_details_step_completed,
        dso.is_set_up_a_payment_method_step_completed,
        dso.is_set_up_basics_completed as is_onboarding_completed,
        dso.is_set_your_org_structure_step_completed,
        datediff(minute, dso.earliest_set_up_basics_step_completed_at, dso.set_up_basics_completed_at) as minutes_in_onboarding,
        datediff(minute, dso.earliest_deel_hr_step_completed_at, dso.deel_hr_completed_at) as minutes_in_deel_hr,
        datediff(day, dso.first_paid_invoice_at, dso.set_up_basics_completed_at) <= 30 as is_activated_30days_after_onboarding,
        datediff(day, dso.first_paid_invoice_at, dso.set_up_basics_completed_at) <= 60 as is_activated_60days_after_onboarding
    from {{ ref('int_organization_onboarding_pivoted') }} as dso
)

select * from final
