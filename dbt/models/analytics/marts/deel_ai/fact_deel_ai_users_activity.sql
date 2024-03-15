-- fact_deel_ai_users_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_ai',
    tags = ['daily']
) }}

-- conversation per user, org , user_category and date
with conversations as (

    select
        conversation_id,
        user_ref as user_id,
        user_category,
        iff(user_category = 'internal', 0, organization_id) as organization_id,
        true as has_activity,
        created_at::date as activity_date
    from {{ ref('stg_deel_wiki__conversations') }}
    where
        not (user_category != 'internal' and organization_id = 0) --exclude non internal users but org_id = 0
    qualify
        row_number()
            over (partition by user_id, iff(user_category = 'internal', 0, organization_id), activity_date, user_category order by activity_date)
        = 1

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
        min(activity_date) as first_active_day
    from conversations
    group by 1, 2, 3

),

-- date spine to fill in missing days
spined as (

    select
        user_first_active_day.user_id,
        user_first_active_day.organization_id,
        user_first_active_day.user_category,
        all_days.date_day
    from user_first_active_day
        left join all_days
            on user_first_active_day.first_active_day <= all_days.date_day  -- all days after the user was first active

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['spined.date_day', 'spined.user_id','spined.organization_id','spined.user_category']) }} as pk,
        spined.date_day,
        spined.user_id,
        spined.organization_id,
        spined.user_category,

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
        ) as is_active_l30_days

    from spined

        left join conversations
            on
                spined.date_day = conversations.activity_date
                and spined.user_id = conversations.user_id
                and spined.organization_id = conversations.organization_id
                and spined.user_category = conversations.user_category

)

select * from final
