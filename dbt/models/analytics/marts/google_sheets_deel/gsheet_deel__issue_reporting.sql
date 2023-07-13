{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

select

    -- IDs
    ir.id_row,

    -- Strings
    ir.issue_,
    ir.description,
    ir.current_shift_manager,
    ir.priority,
    ir.reporter,
    ir.amount_of_users_affected,
    ir.zendesk_links,
    ir.zendesk_ticket_link,

    -- Numerics


    -- Booleans
    ir.is_troubleshooting_done,

    -- Dates
    ir.created_date

    -- Timestamps


    -- Semi-structured data


from
     {{ ref('stg_zendesk_support_deel__issue_reporting') }} as ir
