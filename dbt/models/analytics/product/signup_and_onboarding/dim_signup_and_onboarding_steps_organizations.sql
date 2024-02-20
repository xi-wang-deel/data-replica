-- dim_signup_and_onboarding_steps_organizations.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['hourly', 'product']
) }}

with final_aggregations as (
    select
        *,
        -- adding new step order for organizations as we might have profiles which completed the different steps and the 'last step' and 'time between steps' will be then broken
        lag(current_step) over (partition by organization_id order by current_step_completed_datetime asc) as previous_step,
        lag(current_step_completed_datetime)
            over (partition by organization_id order by current_step_completed_datetime asc)
            as previous_step_completed_datetime,
        datediff(second, previous_step_completed_datetime, current_step_completed_datetime) as seconds_spent_at_each_step,
        datediff(second, previous_step_completed_datetime, current_step_completed_datetime) / 60 as minutes_spent_at_each_step,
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
    from {{ ref('int_organization_onboarding_steps') }}
),

remove_orgs_with_deel_accounts as (
    select distinct dorg.organization_id
    from {{ ref('dim_user') }} as du
        left join {{ ref('stg_deel_public__profile') }} as dp on du.user_id = dp.user_id
        left join {{ ref('stg_deel_public__organizations') }} as dorg on dp.last_organization_id = dorg.organization_id
    where
        (du.email like '%deel.com%' or du.email like '%deel.wtf%')
        and dorg.organization_id is not null
        and dp.profile_type = 'client'
)

select
    fa.organization_id,
    fa.created_date,
    fa.cs_customer_tier,
    fa.onboarding_step_completed_by_profile_id,
    'organization' as profile_type,
    fa.current_step,
    fa.previous_step,
    fa.current_step_completed_datetime,
    fa.previous_step_completed_datetime,
    fa.seconds_spent_at_each_step,
    fa.minutes_spent_at_each_step,
    fa.funnel_steps_number,
    fa.signup_or_onboarding_step,
    sum(coalesce(fa.minutes_spent_at_each_step, 0)) over (partition by fa.organization_id) as total_time_spent_on_all_steps,
    fa.groups_minutes_spent_on_each_step,
    fa.groups_minutes_spent_on_each_step_number
from final_aggregations as fa
    left join remove_orgs_with_deel_accounts as rda
        on fa.organization_id = rda.organization_id
where rda.organization_id is null
