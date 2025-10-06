{{
    config(
        materialized = 'table',
        unique_key = 'daily_active_profiles_id',
        database = env_var('SNOWFLAKE_ANALYTICS_DB'),
        tags = ['alerting_system', 'daily'],
        enabled = false
    )
}}

-- Define model-level variables:
-- Consider a user active if they logged in the previous login activity window
{% set login_activity_window_str = '2 week' %}
-- Only save data into table since min_date, to save storage
-- we intend not to use more than 10 weeks worth of data for alerting
{% set daily_active_profiles_min_date_str  = '2022-06-20' %}

with

date_spine as (
    select date
    from {{ ref('dim_date') }}
    where date <= current_date()
),

-- Login activity section
-- Reconstructing daily logins per profile
daily_logins as (
    select distinct
        profile_snapshot.profile_id,
        dim_profile.email,
        to_date(profile_snapshot.last_login) as login_date
    from {{ ref('deel_public__profile_snapshot') }} as profile_snapshot
    -- This join ensures the current email addresses of the profile is used
    join {{ ref('dim_profile') }}
        on profile_snapshot.email = dim_profile.email
),

daily_login_dimensions as (
    select
        profile_id,
        email,

        login_date
    from daily_logins
),

daily_login_activity as (
    select
        date_spine.date,
        daily_login_dimensions.email,

        boolor_agg(date_spine.date = daily_login_dimensions.login_date) as has_logged_in,
        boolor_agg(daily_login_dimensions.profile_id is not null) as has_logged_in_recently
    from date_spine
    left join daily_login_dimensions
        on date_spine.date <= (daily_login_dimensions.login_date + interval '{{ login_activity_window_str }}' )
        and date_spine.date >= daily_login_dimensions.login_date
    -- Only use dates that have email address
    where daily_login_dimensions.email is not null
    -- Filter data since min date, but consider login window as well
    -- e.g. log in on 2021-12-29 should qualify as active profile for 2022-01-01
    and date_spine.date >= (to_date('{{ daily_active_profiles_min_date_str }}') - interval '{{ login_activity_window_str }}')
    group by 1,2
),

-- Contract activity section
filtered_contract_history as (
    select *
    from {{ ref('fact_contract_history') }}
    where status not in ('cancelled', 'user_cancelled') -- TODO: Maybe this should only filter out "cancelled", and not "user_cancelled".
    and date >= to_date('{{ daily_active_profiles_min_date_str }}')
),

daily_contract_activity as (
    select
        filtered_contract_history.date,
        filtered_contract_history.contract_id,
        filtered_contract_history.status,

        filtered_contract_history.contractor_profile_id,
        filtered_contract_history.client_profile_id,
        filtered_contract_history.creator_profile_id,

        filtered_contract_history.invited_contractor_email,
        filtered_contract_history.invited_client_email,
        dim_profile.email as creator_email -- TODO: Add creator_email to fact_contract_history?
    from filtered_contract_history
    left join {{ ref('dim_profile') }}
        on dim_profile.profile_id = filtered_contract_history.creator_profile_id
),

-- Preparing different type of profile activities to be unioned
daily_contract_activity_contractors as (
    select
        date,
        contract_id,
        status,
        contractor_profile_id as profile_id,
        invited_contractor_email as email,
        'contractor' as role,

        true as has_contract_activity,
        false as has_logged_in,
        false as has_logged_in_recently
    from daily_contract_activity
    where invited_contractor_email is not null
),

daily_contract_activity_client as (
    select
        date,
        contract_id,
        status,
        client_profile_id as profile_id,
        invited_client_email as email,
        'client' as role,

        true as has_contract_activity,
        false as has_logged_in,
        false as has_logged_in_recently
    from daily_contract_activity
    where invited_client_email is not null
),

daily_contract_activity_creators as (
    select
        date,
        contract_id,
        status,
        creator_profile_id as profile_id,
        creator_email as email,
        'creator' as role,

        true as has_contract_activity,
        false as has_logged_in,
        false as has_logged_in_recently
    from daily_contract_activity
    where creator_email is not null
),

daily_login_activity_conformed as (
    select
        date,
        null as contract_id,
        null as status,
        null as profile_id,
        email,
        null as role,

        false as has_contract_activity,
        has_logged_in,
        has_logged_in_recently
    from daily_login_activity
),

daily_contract_activity_unioned as (
    select * from daily_contract_activity_contractors
    union all
    select * from daily_contract_activity_client
    union all
    select * from daily_contract_activity_creators
    union all
    select * from daily_login_activity_conformed
),

daily_aggregated_activity as (
    select
        {{ dbt_utils.generate_surrogate_key(['date', 'email']) }} as daily_active_profile_id, -- TODO: check if we have null emails

        date,
        email,

        array_agg(distinct contract_id) as contract_ids,
        array_agg(distinct status) as statuses,
        array_agg(distinct profile_id) as profile_ids,
        array_agg(distinct role) as roles,

        boolor_agg(has_contract_activity) as has_contract_activity,
        boolor_agg(has_logged_in) as has_logged_in,
        boolor_agg(has_logged_in_recently) as has_logged_in_recently
    from daily_contract_activity_unioned
    where date >= to_date('{{ daily_active_profiles_min_date_str }}')
    group by date, email
)

select * from daily_aggregated_activity
