-- int_organization_deel_ai_monthly.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily']
  )
}}

-- import date values for date spine
with date_base as (

    select date as reporting_date
    from {{ ref('int_date') }}
    where
        date between '2023-08-15'  -- minimum date of conversation
        and current_date()

),

-- users with conversation
users as (

    select distinct
        user_id,
        organization_id,
        true as has_activity,
        conversation_initiated_at::date as activity_date
    from {{ ref('int_deel_ai_conversation_messages') }}
    where
        organization_id is not null
        and organization_id != '0'  -- internal users excluded
        and user_category in ('client', 'worker')

),

user_first_active_day as (

    select
        user_id,
        organization_id,
        min(activity_date) as first_active_day
    from users
    group by 1, 2

),

-- date spine to fill in missing days
spined as (

    select
        user_first_active_day.user_id,
        user_first_active_day.organization_id,
        date_base.reporting_date
    from date_base
        left join user_first_active_day
            on date_base.reporting_date >= user_first_active_day.first_active_day  -- all days after the user was first active

),

user_activity as (

    select
        spined.reporting_date,
        date_trunc('month', spined.reporting_date) as reporting_month,
        spined.user_id,
        spined.organization_id,

        coalesce(users.has_activity, false) as is_active_today,
        max(is_active_today) over (
            partition by spined.user_id
            order by spined.reporting_date
            rows between 29 preceding and current row
        ) as is_active_l30_days  -- check activity in the last 30 days

    from spined
        left join users
            on
                spined.reporting_date = users.activity_date
                and spined.user_id = users.user_id
                and spined.organization_id = users.organization_id

),

-- conversations per organization and month
monthly_conversations as (

    select
        organization_id,
        date_trunc('month', conversation_initiated_at) as conversation_month,
        count(distinct conversation_id) as count_ai_conversations
    from {{ ref('int_deel_ai_conversation_messages') }}
    where
        organization_id is not null
        and organization_id != '0'  -- internal users excluded
        and user_category in ('client', 'worker', 'deel_everywhere')
    group by 1, 2

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['user_activity.reporting_month', 'user_activity.organization_id']) }} as unique_key,
        user_activity.reporting_month,
        user_activity.organization_id,
        max(user_activity.is_active_l30_days) > 0 as has_active_ai_usage,
        count(distinct case when user_activity.is_active_l30_days > 0 then user_activity.user_id end) as count_active_ai_users,
        coalesce(monthly_conversations.count_ai_conversations, 0) as count_ai_conversations
    from user_activity
        left join monthly_conversations
            on
                user_activity.organization_id = monthly_conversations.organization_id
                and user_activity.reporting_month = monthly_conversations.conversation_month
    group by user_activity.reporting_month, user_activity.organization_id, monthly_conversations.count_ai_conversations -- noqa

)

select *
from final
