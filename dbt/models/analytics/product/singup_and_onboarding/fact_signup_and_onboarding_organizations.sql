{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

select
    organization_id,
    created_date,
    profile_type,
    max(case when current_step = 'PROFILE_COMPLETED' then current_step_completed_datetime end) as signup_completed_datetime,
    max(case when current_step = 'ONBOARDING_COMPLETED' then current_step_completed_datetime end) as onboarding_completed_datetime,
    datediff(minute,signup_completed_datetime, onboarding_completed_datetime) as minutes_in_onboarding
from {{ ref('dim_signup_and_onboarding_steps_organizations') }}
group by 1,2,3
order by 1