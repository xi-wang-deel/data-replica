{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

with remove_duplicates as (
    select distinct -- get unique rows and types for each Profile_id. There are many IDs in the original table for the same profile and step.
        pe.profile_id,
        pe.type,
        pe.payload,
        trim(pe.payload['current'], '"') as current_step,
        pe.created_at as current_step_completed_datetime
    from {{ active_snapshot('profile_events_snapshot') }} pe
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
        case
            when rd.current_step = 'USER_REGISTERED' and profile_type = 'contractor' then 1
            when rd.current_step = 'PROFILE_TYPE_CHOSEN' and profile_type = 'contractor' then 2
            when rd.current_step = 'USER_VERIFIED' and profile_type = 'contractor' then 3
            when rd.current_step = 'COMPANY_CREATED' and profile_type = 'contractor' then 4
            when rd.current_step = 'COMPANY_ADDRESS_UPDATED' and profile_type = 'contractor' then 5
            when rd.current_step = 'PROFILE_COMPLETED' and profile_type = 'contractor' then 6
            when rd.current_step = 'SIGN_YOUR_CONTRACT' and profile_type = 'contractor' then 7
            when rd.current_step = 'CREATE_A_CONTRACT' and profile_type = 'contractor' then 8
            when rd.current_step = 'VERIFY_YOUR_IDENTITY' and profile_type = 'contractor' then 9
            when rd.current_step = 'VERIFY_YOUR_SHAREHOLDERS' and profile_type = 'contractor' then 10
            when rd.current_step = 'UPLOAD_COMPLIANCE_DOCUMENTS' and profile_type = 'contractor' then 11
            when rd.current_step = 'SET_A_WITHDRAWAL_METHOD' and profile_type = 'contractor' then 12
            when rd.current_step = 'ONBOARDING_COMPLETED' and profile_type = 'contractor' then 13
        end as funnel_steps_number,  -- will add all other profile types steps gradually
        case
            when rd.current_step in ('USER_REGISTERED', 'PROFILE_TYPE_CHOSEN', 'USER_VERIFIED', 'COMPANY_CREATED', 'COMPANY_ADDRESS_UPDATED', 'PROFILE_COMPLETED') then 'signup_step'
            when rd.current_step in ('SIGN_YOUR_CONTRACT', 'CREATE_A_CONTRACT', 'VERIFY_YOUR_IDENTITY', 'VERIFY_YOUR_SHAREHOLDERS', 'UPLOAD_COMPLIANCE_DOCUMENTS', 'UPLOAD_COMPLIANCE_DOCUMENTS', 'SET_A_WITHDRAWAL_METHOD', 'ONBOARDING_COMPLETED') then 'onboarding_step'
        end as signup_or_onboarding_step -- will add all other profile types steps gradually
    from {{ active_snapshot('profile_snapshot') }} dp
    left join remove_duplicates rd on rd.profile_id = dp.profile_id
    where dp.created_at > '2022-07-07 06:00:00.000000000'
        and dp.profile_id != 499372 -- this user has a bug - the first step is s sign_your_contract which should not be possible and its messing the results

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
    ac.funnel_steps_number,
    ac.signup_or_onboarding_step,
    sum(ifnull(seconds_spent_at_each_step,0)) over (partition by ac.profile_id ) as total_time_spent_on_all_steps
from additional_aggregations ac

