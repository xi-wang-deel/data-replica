-- fact_slack_users_analytics_weekly

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'slack_deel',
    tags = ['people'],
    )
}}


with base as (
    select
        first_value(work_email) over (partition by slack_user_id order by date asc) as original_email,
        last_value(work_email) over (partition by slack_user_id order by date asc) as current_email,
        slack_user_id,
        preferred_name,
        job_title,
        location,
        manager_preferred_name,
        department,
        date,
        date_trunc(week, date) as week,
        user_claimed_date,
        channel_messages_posted_count,
        files_added_count,
        messages_posted_count,
        reactions_added_count,
        search_count,
        slack_calls_count,
        slack_huddles_count,
        total_calls_count,
        is_active_android,
        is_active_apps,
        is_active_desktop,
        is_active_ios,
        is_active_slack_connect,
        is_active_workflows,
        is_billable_seat,
        is_guest,
        is_active,
        was_never_claimed
    from {{ ref('int_slack_users_analytics_daily') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['slack_user_id', 'date_trunc(week,date)']) }} as unique_key,
        original_email,
        current_email,
        slack_user_id,
        max(preferred_name) as preferred_name,
        max(job_title) as job_title,
        max(location) as location,
        max(manager_preferred_name) as manager_preferred_name,
        max(department) as department,
        date_trunc(week, date) as week,
        sum(channel_messages_posted_count) as total_channel_msg,
        sum(files_added_count) as total_files_sent,
        sum(messages_posted_count) as total_messages_sent,
        sum(reactions_added_count) as total_reactions,
        sum(search_count) as total_searches,
        sum(slack_calls_count) as total_slack_calls,
        sum(slack_huddles_count) as total_huddles,
        sum(total_calls_count) as total_calls_count,
        sum(case when is_active then 1 else 0 end) as total_active_days,
        max(is_active_android) as has_used_android,
        max(is_active_apps) as has_used_apps,
        max(is_active_desktop) as has_used_desktop,
        max(is_active_ios) as has_used_ios,
        max(is_active_slack_connect) as has_used_slack_connect,
        max(is_active_workflows) as has_used_workflows,
        max(is_billable_seat) as was_billable_seat,
        max(is_guest) as was_guest,
        round(div0(total_messages_sent, total_active_days), 1) as avg_daily_messages,
        was_never_claimed
    from base
    group by all
)


select *
from final

qualify row_number() over (partition by slack_user_id, week order by week) = 1
