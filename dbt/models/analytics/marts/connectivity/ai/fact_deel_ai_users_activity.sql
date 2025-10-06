-- fact_deel_ai_users_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_ai',
    tags = ['hourly']
) }}

-- conversation per user, org, user_category, worker_type and date
with conversations as (

    select distinct
        conversation_id,
        user_id,
        organization_id,
        user_category,
        worker_type,
        true as has_activity,
        conversation_initiated_at::date as activity_date
    from {{ ref('int_deel_ai_conversation_messages') }}
    where
        organization_id is not null
        and message_type = 'ai'
    qualify
        row_number() over (partition by user_id, organization_id, user_category, worker_type, activity_date order by activity_date) = 1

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
        user_category,
        worker_type,
        min(activity_date) as first_active_day
    from conversations
    group by 1, 2, 3, 4

),

-- date spine to fill in missing days
spined as (

    select
        user_first_active_day.user_id,
        user_first_active_day.organization_id,
        user_first_active_day.user_category,
        user_first_active_day.worker_type,
        all_days.date_day
    from user_first_active_day
        left join all_days
            on user_first_active_day.first_active_day <= all_days.date_day  -- all days after the user was first active

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['spined.date_day', 'spined.user_id', 'spined.organization_id',
            'spined.user_category', 'spined.worker_type']) }} as pk,
        spined.date_day,
        spined.user_id,
        spined.organization_id,
        spined.user_category,
        spined.worker_type,

        coalesce(conversations.has_activity, false) as is_active_today,

        max(is_active_today) over (
            partition by spined.user_id, spined.user_category, spined.worker_type
            order by spined.date_day
            rows between 6 preceding and current row
        ) as is_active_l7_days,

        max(is_active_today) over (
            partition by spined.user_id, spined.user_category, spined.worker_type
            order by spined.date_day
            rows between 13 preceding and current row
        ) as is_active_l14_days,

        max(is_active_today) over (
            partition by spined.user_id, spined.user_category, spined.worker_type
            order by spined.date_day
            rows between 29 preceding and current row
        ) as is_active_l30_days,

        is_active_today and max(is_active_today)
            over (
                partition by spined.user_id, spined.user_category, spined.worker_type
                order by spined.date_day
                rows between 1 following and 7 following
            )
            as is_retained_next_7d,


        is_active_today and max(is_active_today)
            over (
                partition by spined.user_id, spined.user_category, spined.worker_type
                order by spined.date_day
                rows between 1 following and 14 following
            )
            as is_retained_next_14d,


        is_active_today and max(is_active_today)
            over (
                partition by spined.user_id, spined.user_category, spined.worker_type
                order by spined.date_day
                rows between 1 following and 30 following
            )
            as is_retained_next_30d

    from spined

        left join conversations
            on
                spined.date_day = conversations.activity_date
                and spined.user_id = conversations.user_id
                and spined.organization_id = conversations.organization_id
                and spined.user_category = conversations.user_category
                and spined.worker_type = conversations.worker_type

)

select * from final
