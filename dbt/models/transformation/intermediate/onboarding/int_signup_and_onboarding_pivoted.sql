-- int_signup_and_onboarding_steps_pivoted

{{ config(
    materialized = 'table',
    schema = 'onboarding',
    unique_key = ['profile_id'],
    tags = ['hourly', 'product']
) }}

-- returning every unique onboarding step
{% set signup_and_onboarding_steps = dbt_utils.get_column_values(
        table=ref('stg_deel_public__profile_events'),
        where="type = 'onboarding.step_completed'",
        column='payload:current::varchar',
        default=['None']
) %}

with int_signup_and_onboarding as (
    select *
    from {{ ref('int_signup_and_onboarding') }}
),

profiles as (
    select
        profile_id,
        is_employee,
        created_at
    from {{ ref('stg_deel_public__profile') }}
),

-- pivoting the onboarding steps so that each step is a column and the value is the timestamp of when it was completed
pivoting_table as (
    select
        profile_id,
        {% for step in signup_and_onboarding_steps %} --noqa: LT02
            max(case when current_step = '{{ step }}' then current_step_completed_at end) as "{{ step }}" --noqa: LT02
            {% if not loop.last %}, {% endif %} --noqa: LT02
        {% endfor %} --noqa: LT02
    from int_signup_and_onboarding
    group by profile_id
),

-- getting the latest step completed for each profile
latest_step as (
    select
        profile_id,
        profile_type,
        current_step,
        current_step_completed_at
    from int_signup_and_onboarding
    qualify row_number() over (partition by profile_id order by current_step_completed_at desc) = 1
),

-- joining the pivoted table with the latest_step cte to get the profile type and current step
final as (
    select
        pivoting_table.*,
        profiles.created_at,
        profiles.is_employee,
        latest_step.profile_type,
        latest_step.current_step,
        latest_step.current_step_completed_at,
        -- calculating the time spent between the first and last step
        datediff(minute, profiles.created_at, pivoting_table.profile_completed) as signup_minutes_start_to_finish,
        datediff(minute, pivoting_table.profile_completed, pivoting_table.onboarding_completed) as onboarding_minutes_start_to_finish
    from pivoting_table
        left join latest_step
            on pivoting_table.profile_id = latest_step.profile_id
        left join profiles
            on pivoting_table.profile_id = profiles.profile_id
-- filtering out accounts that don't follow the correct pattern (about 590 profiles as of 2023-10)
-- where datediff(minute, pivoting_table.profile_completed, pivoting_table.onboarding_completed) > 0
)

select * from final
