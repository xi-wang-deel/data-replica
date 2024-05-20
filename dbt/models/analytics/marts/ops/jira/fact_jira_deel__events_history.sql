-- fact_jira_deel__events_history.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'jira',
    tags = ['jira']
) }}

with final as (
    select
        -- IDs
        unique_pk_id,
        issue_id,

        -- Strings
        event_category,
        case
            when is_event_category_first_activity = true then concat('Initial ', event_starting_name)
            when
                is_event_category_first_activity = false
                and is_event_category_last_activity = false
                then concat(event_starting_name, ' Update')
            when is_event_category_last_activity = true then concat('Last ', event_starting_name)
        end as event_subcategory,
        author_name,
        event_starting_name,
        event_starting_value_raw,
        event_starting_value_name,
        event_ending_name,
        event_ending_value_raw,
        event_ending_value_name,
        event_status,
        event_assignee,

        -- Numerics
        event_category_activity_sequence_order_asc,
        event_category_activity_sequence_order_desc,
        event_duration_in_seconds,
        response_time_in_seconds,

        -- Booleans
        is_event_category_first_activity,
        is_event_category_last_activity,

        -- Dates

        -- Timestamps
        event_started_at,
        event_ended_at,
        response_time_at

        -- Semi-structured data

    from
        {{ ref('int_jira_deel__events_history') }}
)

select *
from
    final
