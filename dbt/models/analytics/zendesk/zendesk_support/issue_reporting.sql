{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

select

    -- IDs
    id_row,

    -- Strings
    issue,
    description,
    current_shift_manager,
    priority,
    reporter,
    amount_of_users_affected,
    zendesk_links,
    zendesk_ticket_link,

    -- Numerics


    -- Booleans
    is_troubleshooting_done,

    -- Dates
    created_date

from
     {{ ref('stg_gsheet_deel__issue_reporting') }}
