-- int_cursor_daily_usage.sql

{{ config(
    materialized = 'table',
    schema = 'data_internal',
    tags = ['daily']
) }}

with cursor_daily_usage as (
    select * from {{ ref('stg_api__cursor_api_daily_usage') }}
),

daily_usage_rolling as (
    select
        usage_date,
        user_id,
        sum(accepted_lines_added + accepted_lines_deleted) over (
            partition by user_id
            order by usage_date
            range between interval '29 days' preceding and current row
        ) as ai_usage_30day_rolling_sum
    from cursor_daily_usage
),

-- Get first usage date for each user
user_first_usage as (
    select
        user_id,
        min(usage_date) as first_usage_date
    from cursor_daily_usage
    group by user_id
),

-- Calculate cumulative users ever active by date
cumulative_users as (
    select
        first_usage_date,
        count(*) as new_users_on_date,
        sum(count(*)) over (
            order by first_usage_date
            rows unbounded preceding
        ) as cumulative_users_ever_active
    from user_first_usage
    group by first_usage_date
),

final as (
    select
        -- Primary Key
        c.cursor_daily_usage_id,

        -- Strings
        c.email as user_email,
        c.client_version,
        c.most_used_model,
        c.tab_most_used_extension as most_used_file_extension_for_tabs,
        c.apply_most_used_extension as most_used_file_extension_for_applies,

        -- Numerics

        -- Requests by feature
        c.composer_requests,
        c.chat_requests,
        c.agent_requests,
        c.cmdk_usages,
        c.bugbot_usages,
        c.composer_requests + c.cmdk_usages + c.chat_requests + c.agent_requests + c.bugbot_usages as total_requests,

        -- Requests by payment type
        c.api_key_reqs,
        c.usage_based_reqs,
        c.subscription_included_reqs,

        -- Accepts and Rejects
        c.total_applies,
        c.total_accepts,
        c.total_rejects,
        c.total_accepts / nullif(c.total_accepts + c.total_rejects, 0) as acceptance_rate,

        -- Completion Suggestions
        c.total_tabs_shown as total_completion_suggestions,
        c.total_tabs_accepted as total_accepted_completion_suggestions,
        c.total_tabs_accepted / nullif(c.total_tabs_shown, 0) as acceptance_rate_for_completion_suggestions,

        -- Lines Changed
        c.accepted_lines_added as lines_added_with_ai,
        c.accepted_lines_deleted as lines_deleted_with_ai,
        c.accepted_lines_added + c.accepted_lines_deleted as lines_changed_with_ai,

        c.total_lines_added,
        c.total_lines_deleted,
        c.total_lines_added + c.total_lines_deleted as total_lines_changed,

        (c.accepted_lines_added + c.accepted_lines_deleted) / nullif((c.total_lines_added + c.total_lines_deleted), 0) as ai_lines_changed_rate,
        c.accepted_lines_added / nullif(c.total_lines_added, 0) as ai_lines_added_rate,
        c.accepted_lines_deleted / nullif(c.total_lines_deleted, 0) as ai_lines_deleted_rate,

        -- Rolling per user
        d.ai_usage_30day_rolling_sum,

        -- Rolling per day
        percent_rank() over (
            partition by c.usage_date
            order by d.ai_usage_30day_rolling_sum
        ) as ai_usage_30day_percentile_rank,

        cumulative_users.cumulative_users_ever_active,
        coalesce(cumulative_users.new_users_on_date, 0) as new_users_on_date,

        -- Dates
        c.usage_date
    from
        cursor_daily_usage as c
        left join daily_usage_rolling as d
            on
                c.user_id = d.user_id
                and c.usage_date = d.usage_date
        left join cumulative_users as cumulative_users
            on c.usage_date = cumulative_users.first_usage_date

)

select *
from final
