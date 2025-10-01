-- fact_github_copilot_daily_usage.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily']
) }}

with final as (
    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['date']) }} as id,

        -- Numerics

        -- User Engagement Metrics
        total_active_users,
        total_engaged_users,
        code_completions_engaged_users,
        chat_engaged_users,
        dotcom_chat_engaged_users,
        pr_engaged_users,

        -- Code Completion Metrics
        completions_code_suggestions,
        completions_code_acceptances,
        completions_lines_suggested,
        completions_lines_accepted,

        -- Chat Metrics
        total_chats,
        chat_insertion_events,
        chat_copy_events,
        chat_lines_accepted,
        total_dotcom_chats,

        -- PR Summary Metrics
        pr_summaries_created,

        -- Overall Productivity Metrics
        total_lines_accepted,

        -- Dates
        cast(date as date) as date,

    from {{ ref('int_github_copilot_metrics') }}
)

select * from final
