-- fact_deel_ai_users_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_ai',
    tags = ['daily']
) }}

-- conversation per user, org and date
with conversations as (

    select
        conversation_id,
        user_ref as user_id,
        organization_id,
        true as has_activity,
        created_at::date as activity_date
    from {{ ref('stg_deel_wiki__conversations') }}
    where user_type = 'DEEL_USER'
    qualify row_number() over (partition by user_id, organization_id, activity_date order by activity_date) = 1

),

all_days as (

    select date as date_day
    from {{ ref('dim_date') }}
    where
        date_day >= '2023-05-21'  -- minimum date of conversation
        and date_day <= current_date

),

user_first_active_day as (

    select
        user_id,
        organization_id,
        min(activity_date) as first_active_day
    from conversations
    group by 1, 2

),

-- date spine to fill in missing days
spined as (

    select
        user_first_active_day.user_id,
        user_first_active_day.organization_id,
        all_days.date_day
    from user_first_active_day
        left join all_days
            on user_first_active_day.first_active_day <= all_days.date_day  -- all days after the user was first active

),

daily_clients as (

    select distinct
        a.date as day,
        a.client_profile_id as client_id,
        b.has_insights_enabled
    from transformation.dbt_contracts.int_all_contracts_activity as a
        inner join analytics.dbt_postgres_rds.dim_organization as b
            on a.organization_id = b.organization_id
    where a.client_profile_id is not null
),

--running clients
c30d as (
    select
        dateadd('day', -29, dd.date_day) as window_start_date_30d,
        dd.date_day as window_end_date,
        count(distinct case when dc30.has_insights_enabled then dc30.client_id end) as running_30d_insights_enabled_active_clients
    from all_days as dd
        inner join daily_clients as dc30
            on dc30.day between window_start_date_30d and window_end_date
    group by 1, 2
),

c14d as (
    select
        dateadd('day', -13, dd.date_day) as window_start_date_14d,
        dd.date_day as window_end_date,
        count(distinct case when dc14.has_insights_enabled then dc14.client_id end) as running_14d_insights_enabled_active_clients
    from
        all_days as dd
        inner join daily_clients as dc14
            on dc14.day between window_start_date_14d and window_end_date

    group by 1, 2
),

c7d as (
    select
        dateadd('day', -6, dd.date_day) as window_start_date_7d,
        dd.date_day as window_end_date,
        count(distinct case when dc7.has_insights_enabled then dc7.client_id end) as running_7d_insights_enabled_active_clients
    from
        all_days as dd
        inner join daily_clients as dc7
            on dc7.day between window_start_date_7d and window_end_date

    group by 1, 2
),

running_clients as (

    select
        dd.date_day as window_end_date,
        c7d.window_start_date_7d,
        c7d.running_7d_insights_enabled_active_clients,
        c14d.window_start_date_14d,
        c14d.running_14d_insights_enabled_active_clients,
        c30d.window_start_date_30d,
        c30d.running_30d_insights_enabled_active_clients


    from all_days as dd
        left join c30d on dd.date_day = c30d.window_end_date
        left join c14d on dd.date_day = c14d.window_end_date
        left join c7d on dd.date_day = c7d.window_end_date


),

final as (

    select
        spined.date_day,
        spined.user_id,
        spined.organization_id,

        coalesce(conversations.has_activity, false) as is_active_today,

        max(is_active_today) over (
            partition by spined.user_id
            order by spined.date_day
            rows between 6 preceding and current row
        ) as is_active_l7_days,

        max(is_active_today) over (
            partition by spined.user_id
            order by spined.date_day
            rows between 13 preceding and current row
        ) as is_active_l14_days,

        max(is_active_today) over (
            partition by spined.user_id
            order by spined.date_day
            rows between 29 preceding and current row
        ) as is_active_l30_days,

        running_clients.window_start_date_7d,
        running_clients.window_start_date_14d,
        running_clients.window_start_date_30d,
        running_clients.window_end_date,
        running_clients.running_7d_insights_enabled_active_clients,
        running_clients.running_14d_insights_enabled_active_clients,
        running_clients.running_30d_insights_enabled_active_clients

    from spined

        left join conversations
            on
                spined.date_day = conversations.activity_date
                and spined.user_id = conversations.user_id
                and spined.organization_id = conversations.organization_id

        left join running_clients
            on spined.date_day = running_clients.window_end_date

)

select * from final
