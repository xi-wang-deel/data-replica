-- slack_deel__support_zd_issue_reporting.sql.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'slack_deel',
    tags = ['hourly'],
  )
}}

with final as (
    select

        -- IDs
        channel_message_id,


        -- Strings
        people_impacted,
        issue_category,
        requester_email,
        shift_manager,

        issue_description,
        steps_to_reproduce,
        relevant_links,
        emoji_reactions,
        emoji_handling_process,

        -- Numerics


        -- Booleans


        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- JSON

    from {{ ref('int_slack_deel__support_zd_issue_reporting') }}
)

select *
from final
