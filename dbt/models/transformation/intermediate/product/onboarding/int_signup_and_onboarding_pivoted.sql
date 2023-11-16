-- int_signup_and_onboarding_steps_pivoted

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    unique_key = ['profile_id'],
    tags = ['hourly', 'product']
) }}

-- returning every unique onboarding step
{% set signup_and_onboarding_steps = dbt_utils.get_column_values(
        table=ref('stg_deel_public__profile_events'),
        where="type = 'onboarding.step_completed'",
        column='payload:current::varchar',
) %}

with int_signup_and_onboarding as (
    select *
    from {{ ref('int_signup_and_onboarding') }}
),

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

final as (
    select
        *,
        -- calculating the time spent between the first and last step
        datediff(day, user_registered, onboarding_completed) as days_start_to_finish
    from pivoting_table
    -- filtering out accounts that don't follow the correct pattern (about 590 profiles as of 2023-10)
    where datediff(day, user_registered, onboarding_completed) > 0
)

select * from final
