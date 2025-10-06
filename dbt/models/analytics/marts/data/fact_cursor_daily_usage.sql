-- fact_cursor_daily_usage.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily']
) }}

with final as (
    select
    -- Primary Key
        cursor_daily_usage_id,

        -- Strings
        user_email,
        client_version,
        most_used_model,
        most_used_file_extension_for_tabs,
        most_used_file_extension_for_applies,

        -- Numerics

        -- Requests by feature
        composer_requests,
        chat_requests,
        agent_requests,
        cmdk_usages,
        bugbot_usages,
        total_requests,

        -- Requests by payment type
        api_key_reqs,
        usage_based_reqs,
        subscription_included_reqs,

        -- Accepts and Rejects
        total_applies,
        total_accepts,
        total_rejects,
        acceptance_rate,

        -- Completion Suggestions
        total_completion_suggestions,
        total_accepted_completion_suggestions,
        acceptance_rate_for_completion_suggestions,

        -- Lines Changed
        lines_added_with_ai,
        lines_deleted_with_ai,
        lines_changed_with_ai,

        total_lines_added,
        total_lines_deleted,
        total_lines_changed,

        ai_lines_changed_rate,
        ai_lines_added_rate,
        ai_lines_deleted_rate,

        -- Rolling per user
        ai_usage_30day_rolling_sum,

        -- Rolling per day
        ai_usage_30day_percentile_rank,

        cumulative_users_ever_active,
        new_users_on_date,

        -- Dates
        usage_date

    from {{ ref('int_cursor_daily_usage') }}
)

select * from final
