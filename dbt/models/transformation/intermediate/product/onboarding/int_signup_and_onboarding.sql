-- int_signup_and_onboarding_steps

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    unique_key = ['profile_step_id'],
    tags = ['hourly', 'product']
) }}

-- returning every unique onboarding step
{% set signup_and_onboarding_steps = dbt_utils.get_column_values(
        table=ref('stg_deel_public__profile_events'),
        where="type = 'onboarding.step_completed'",
        column='payload:current::varchar',
) %}

with public_profile as (
    select *
    from {{ ref('stg_deel_public__profile') }}
),

remove_profiles_with_deel_emails as (
    select distinct public_profile.profile_id
    from public_profile
        left join {{ ref('stg_deel_public__users') }} as public_users
            on public_profile.user_id = public_users.user_id
    where (public_users.email like '%deel.com%' or public_users.email like '%deel.wtf%')
),

getting_onboarding_steps as (
    -- getting unique rows and types for each profile_id - there are profile_id's in the original table for the same profile and step
    select
        profile_events.profile_id,
        case when public_profile.profile_type = 'contractor' and public_profile.is_employee = 'true' then 'eor' else public_profile.profile_type end as profile_type,  -- will add all profile types incrementally
        profile_events.current_step,
        profile_events.created_at as current_step_completed_at
    from {{ ref('stg_deel_public__profile_events') }} as profile_events
        inner join public_profile
            on profile_events.profile_id = public_profile.profile_id
    where
        profile_events.type = 'onboarding.step_completed'
        -- filtering out datetimes before onboarding steps were implemented - they didn't exist before this
        and profile_events.created_at > '2022-07-07 06:00:00.000000000'
        and profile_events.profile_id not in (select profile_id from remove_profiles_with_deel_emails)
    -- filtering out rows with the same current_step but different event_created_at - getting the first event
    qualify row_number() over (partition by profile_events.profile_id, profile_events.current_step order by current_step_completed_at asc) = 1
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['profile_id' , 'profile_type', 'current_step']) }} as profile_step_id,
        *
    from getting_onboarding_steps
)

select * from final
