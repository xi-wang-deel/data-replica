-- dim_signup_and_onboarding_steps.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    tags = ['hourly', 'product'],
    enabled = false
) }}

with remove_duplicates as (
    select distinct -- get unique rows and types for each Profile_id. There are many IDs in the original table for the same profile and step.
        pe.profile_id,
        pe.type,
        pe.payload,
        trim(pe.payload['current'], '"') as current_step,
        pe.created_at as current_step_completed_datetime
    from {{ ref('stg_deel_public__profile_events') }} pe
    where
        type = 'onboarding.step_completed'
        and pe.created_at > '2022-07-07 06:00:00.000000000' -- datetime of implementing the onboarding steps
    qualify row_number() over (partition by pe.profile_id, current_step order by current_step_completed_datetime asc) = 1 -- clean rows with the same current_step but different event_created_at. We are getting the first event
),

additional_aggregations as (
    select
        dp.profile_id,
        case when dp.profile_type = 'contractor' and dp.is_employee = 'true' then 'eor' else dp.profile_type end as profile_type,  -- will add all profile types incrementally
        rd.type,
        rd.current_step,
        lag(rd.current_step) over (partition by rd.profile_id order by rd.current_step_completed_datetime asc) as previous_step,
        rd.current_step_completed_datetime,
        lag(rd.current_step_completed_datetime) over (partition by rd.profile_id order by rd.current_step_completed_datetime asc) as previous_step_completed_datetime,
        datediff(second, previous_step_completed_datetime, rd.current_step_completed_datetime) as seconds_spent_at_each_step,
        datediff(second, previous_step_completed_datetime, rd.current_step_completed_datetime) / 60 as minutes_spent_at_each_step,
        case
            --contractor steps
           when rd.current_step = 'USER_REGISTERED' and dp.profile_type = 'contractor' and dp.is_employee = false then 1
            when rd.current_step = 'PROFILE_TYPE_CHOSEN' and dp.profile_type = 'contractor' and dp.is_employee = false then 2
            when rd.current_step = 'USER_VERIFIED' and dp.profile_type = 'contractor' and dp.is_employee = false then 3
            when rd.current_step = 'COMPANY_CREATED' and dp.profile_type = 'contractor' and dp.is_employee = false then 4
            when rd.current_step = 'COMPANY_ADDRESS_UPDATED' and dp.profile_type = 'contractor' and dp.is_employee = false then 5
            when rd.current_step = 'PROFILE_COMPLETED' and dp.profile_type = 'contractor' and dp.is_employee = false then 6
            when rd.current_step = 'SIGN_YOUR_CONTRACT' and dp.profile_type = 'contractor' and dp.is_employee = false then 7
            when rd.current_step = 'CREATE_A_CONTRACT' and dp.profile_type = 'contractor' and dp.is_employee = false then 8
            when rd.current_step = 'VERIFY_YOUR_IDENTITY' and dp.profile_type = 'contractor' and dp.is_employee = false then 9
            when rd.current_step = 'VERIFY_YOUR_SHAREHOLDERS' and dp.profile_type = 'contractor' and dp.is_employee = false then 10
            when rd.current_step = 'UPLOAD_COMPLIANCE_DOCUMENTS' and dp.profile_type = 'contractor' and dp.is_employee = false then 11
            when rd.current_step = 'SET_A_WITHDRAWAL_METHOD' and dp.profile_type = 'contractor' and dp.is_employee = false then 12
            when rd.current_step = 'ONBOARDING_COMPLETED' and dp.profile_type = 'contractor' and dp.is_employee = false then 13
            -- client steps
            when rd.current_step = 'USER_REGISTERED' and dp.profile_type = 'client' then 1
            when rd.current_step = 'FIRST_TEAM_CREATED' and dp.profile_type = 'client' then 2
            when rd.current_step = 'USER_VERIFIED' and dp.profile_type = 'client' then 3
            when rd.current_step = 'FIRST_LEGAL_ENTITY_CREATED' and dp.profile_type = 'client' then 4
            when rd.current_step = 'FIRST_LEGAL_ENTITY_ADDRESS_UPDATED' and dp.profile_type = 'client' then 5
            when rd.current_step = 'PROFILE_COMPLETED' and dp.profile_type = 'client' then 6
            when rd.current_step = 'PROVIDE_YOUR_COMPANY_DETAILS' and dp.profile_type = 'client' then 7
            when rd.current_step = 'CREATE_A_CONTRACT' and dp.profile_type = 'client' then 8
            when rd.current_step = 'SET_UP_A_PAYMENT_METHOD' and dp.profile_type = 'client' then 9
            when rd.current_step = 'ONBOARDING_COMPLETED' and dp.profile_type = 'client' then 10
            -- eor steps
            when rd.current_step = 'USER_REGISTERED' and dp.profile_type = 'contractor' and dp.is_employee = true then 1
            when rd.current_step = 'USER_VERIFIED' and dp.profile_type = 'contractor' and dp.is_employee = true then 2
            when rd.current_step = 'PERSONAL_GENERAL_UPDATED' and dp.profile_type = 'contractor' and dp.is_employee = true then 3
            when rd.current_step = 'PERSONAL_ADDRESS_UPDATED' and dp.profile_type = 'contractor' and dp.is_employee = true then 4
            when rd.current_step = 'PROFILE_COMPLETED' and dp.profile_type = 'contractor' and dp.is_employee = true then 5
            when rd.current_step = 'ADDITIONAL_DETAILS' and dp.profile_type = 'contractor' and dp.is_employee = true then 6
            when rd.current_step = 'PAYROLL_AND_COMPLIANCE_INFO' and dp.profile_type = 'contractor' and dp.is_employee = true then 7
            when rd.current_step = 'COMPLIANCE_DOCS' and dp.profile_type = 'contractor' and dp.is_employee = true then 8
            when rd.current_step = 'SIGN_YOUR_CONTRACT' and dp.profile_type = 'contractor' and dp.is_employee = true then 9
            when rd.current_step = 'SEXUAL_HARASSMENT_TRAINING' and dp.profile_type = 'contractor' and dp.is_employee = true then 10
            when rd.current_step = 'ONBOARDING_COMPLETED' and dp.profile_type = 'contractor' and dp.is_employee = true then 11
        end as funnel_steps_number,  -- will add all other profile types steps gradually
        case
            when rd.current_step in ('USER_REGISTERED', 'PROFILE_TYPE_CHOSEN', 'USER_VERIFIED', 'COMPANY_CREATED', 'COMPANY_ADDRESS_UPDATED', 'PROFILE_COMPLETED', 'FIRST_TEAM_CREATED', 'FIRST_LEGAL_ENTITY_CREATED', 'FIRST_LEGAL_ENTITY_ADDRESS_UPDATED', 'PERSONAL_GENERAL_UPDATED', 'PERSONAL_ADDRESS_UPDATED') then 'signup_step'
            when rd.current_step in ('SIGN_YOUR_CONTRACT', 'CREATE_A_CONTRACT', 'VERIFY_YOUR_IDENTITY', 'VERIFY_YOUR_SHAREHOLDERS', 'UPLOAD_COMPLIANCE_DOCUMENTS', 'UPLOAD_COMPLIANCE_DOCUMENTS', 'SET_A_WITHDRAWAL_METHOD', 'ONBOARDING_COMPLETED', 'PROVIDE_YOUR_COMPANY_DETAILS', 'SET_UP_A_PAYMENT_METHOD', 'COMPLIANCE_DOCS', 'ADDITIONAL_DETAILS', 'PAYROLL_AND_COMPLIANCE_INFO', 'SEXUAL_HARASSMENT_TRAINING') then 'onboarding_step'
        end as signup_or_onboarding_step, -- will add all other profile types steps gradually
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
         end as groups_minutes_spent_on_each_step_number
    from {{ ref('stg_deel_public__profile') }} dp
    left join remove_duplicates rd on rd.profile_id = dp.profile_id
    where dp.created_at > '2022-07-07 06:00:00.000000000'
        and dp.profile_id != 499372 -- this user has a bug - the first step is s sign_your_contract which should not be possible and its messing the results
),

remove_profiles_with_deel_emails as (
select distinct dp.profile_id
from {{ ref('stg_deel_public__profile') }} dp
left join {{ ref('dim_user') }} du on du.user_id = dp.user_id
where (du.email like '%deel.com%' or du.email like '%deel.wtf%')
)


select
    ac.profile_id,
    ac.profile_type,
    ac.type,
    ac.current_step,
    ac.previous_step,
    ac.current_step_completed_datetime,
    ac.previous_step_completed_datetime,
    ac.seconds_spent_at_each_step,
    ac.minutes_spent_at_each_step,
    ac.funnel_steps_number,
    ac.signup_or_onboarding_step,
    sum(ifnull(ac.seconds_spent_at_each_step,0)) over (partition by ac.profile_id) as total_time_spent_on_all_steps,
    ac.groups_minutes_spent_on_each_step,
    ac.groups_minutes_spent_on_each_step_number
from additional_aggregations ac
left join remove_profiles_with_deel_emails rde
    on rde.profile_id = ac.profile_id
where rde.profile_id is null
