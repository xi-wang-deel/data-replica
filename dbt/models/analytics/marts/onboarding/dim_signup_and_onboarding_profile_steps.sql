-- dim_signup_and_onboarding_profile_steps 

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    unique_key = ['profile_step_id'],
    tags = ['hourly', 'product']
) }}

{% set signup_steps = [
    'USER_REGISTERED',
    'PROFILE_TYPE_CHOSEN',
    'USER_VERIFIED',
    'COMPANY_CREATED',
    'COMPANY_ADDRESS_UPDATED',
    'PROFILE_COMPLETED',
    'FIRST_TEAM_CREATED',
    'FIRST_LEGAL_ENTITY_CREATED',
    'FIRST_LEGAL_ENTITY_ADDRESS_UPDATED',
    'PERSONAL_GENERAL_UPDATED',
    'PERSONAL_ADDRESS_UPDATED'
] %}

{% set onboarding_steps = [
    'SIGN_YOUR_CONTRACT',
    'CREATE_A_CONTRACT',
    'VERIFY_YOUR_IDENTITY',
    'VERIFY_YOUR_SHAREHOLDERS',
    'UPLOAD_COMPLIANCE_DOCUMENTS',
    'UPLOAD_COMPLIANCE_DOCUMENTS',
    'SET_A_WITHDRAWAL_METHOD',
    'ONBOARDING_COMPLETED',
    'PROVIDE_YOUR_COMPANY_DETAILS',
    'SET_UP_A_PAYMENT_METHOD',
    'COMPLIANCE_DOCS',
    'ADDITIONAL_DETAILS',
    'PAYROLL_AND_COMPLIANCE_INFO',
    'SEXUAL_HARASSMENT_TRAINING',
    'BANK_DETAILS',
    'CREATE_TIME_OFF_POLICY',
    'SYNC_EMPLOYEE_AND_JOB_INFORMATION',
    'CREATE_EMPLOYEE_ACCOUNT',
    'CONFIGURE_YOUR_ORGANIZATION',
    'VISA_ASSESSMENT_INFORMATION',
    'SUBMIT_ADDITIONAL_DETAILS',
    'PERSONAL_DETAILS_COMPLETED',
    'SIGN_YOUR_AGREEMENT',
    'ADD_BANK_DETAILS',
    'VISA_ASSESSMENT_INFORMATION_ADDITIONAL_QUESTIONS'
] %}

with final as (
    select
        int_signup_and_onboarding.*,
        lag(int_signup_and_onboarding.current_step)
            over (partition by int_signup_and_onboarding.profile_id order by int_signup_and_onboarding.current_step_completed_at)
            as previous_step,
        lag(int_signup_and_onboarding.current_step_completed_at)
            over (partition by int_signup_and_onboarding.profile_id order by int_signup_and_onboarding.current_step_completed_at)
            as previous_step_completed_at,
        round(datediff(minute, previous_step_completed_at, int_signup_and_onboarding.current_step_completed_at) / 60, 2)
            as minutes_spent_at_each_step,
        case
            when minutes_spent_at_each_step >= 0 and minutes_spent_at_each_step <= 10 then '<10m'
            when minutes_spent_at_each_step > 10 and minutes_spent_at_each_step <= 20 then '10m-20m'
            when minutes_spent_at_each_step > 20 and minutes_spent_at_each_step <= 30 then '20m-30m'
            when minutes_spent_at_each_step > 30 and minutes_spent_at_each_step <= 60 then '30m-1h'
            when minutes_spent_at_each_step > 60 and minutes_spent_at_each_step <= 120 then '1h-2h'
            when minutes_spent_at_each_step > 120 and minutes_spent_at_each_step <= 720 then '2h-12h'
            when minutes_spent_at_each_step > 720 and minutes_spent_at_each_step <= 1440 then '12h-1d'
            when minutes_spent_at_each_step > 1440 and minutes_spent_at_each_step <= 2880 then '1d-2d'
            when minutes_spent_at_each_step > 2880 and minutes_spent_at_each_step <= 4320 then '2d-3d'
            when minutes_spent_at_each_step > 4320 and minutes_spent_at_each_step <= 5760 then '3d-4d'
            when minutes_spent_at_each_step > 5760 and minutes_spent_at_each_step <= 7200 then '4d-5d'
            when minutes_spent_at_each_step > 7200 and minutes_spent_at_each_step <= 8640 then '5d-6d'
            when minutes_spent_at_each_step > 8640 and minutes_spent_at_each_step <= 10080 then '6d-7d'
            when minutes_spent_at_each_step > 10080 then '7d<'
        end as groups_minutes_spent_on_each_step,
        case
            when groups_minutes_spent_on_each_step = '<10m' then 1
            when groups_minutes_spent_on_each_step = '10m-20m' then 2
            when groups_minutes_spent_on_each_step = '20m-30m' then 3
            when groups_minutes_spent_on_each_step = '30m-1h' then 4
            when groups_minutes_spent_on_each_step = '1h-2h' then 5
            when groups_minutes_spent_on_each_step = '2h-12h' then 6
            when groups_minutes_spent_on_each_step = '12h-1d' then 7
            when groups_minutes_spent_on_each_step = '1d-2d' then 8
            when groups_minutes_spent_on_each_step = '2d-3d' then 9
            when groups_minutes_spent_on_each_step = '3d-4d' then 10
            when groups_minutes_spent_on_each_step = '4d-5d' then 11
            when groups_minutes_spent_on_each_step = '5d-6d' then 12
            when groups_minutes_spent_on_each_step = '6d-7d' then 13
            when groups_minutes_spent_on_each_step = '7d<' then 14
        end as groups_minutes_spent_on_each_step_number,
        case
            when
                current_step in ('{{ signup_steps | join("', '") }}')
                then 'signup_step'
            when
                current_step in ('{{ onboarding_steps | join("', '") }}')
                then 'onboarding_step'
        end as signup_or_onboarding_step
    from {{ ref('int_signup_and_onboarding') }} as int_signup_and_onboarding
)

select * from final
