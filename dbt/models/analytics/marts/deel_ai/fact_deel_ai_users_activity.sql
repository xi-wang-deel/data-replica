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
        ) as is_active_l30_days

    from spined

        left join conversations
            on
                spined.date_day = conversations.activity_date
                and spined.user_id = conversations.user_id
                and spined.organization_id = conversations.organization_id

)

select * from final
