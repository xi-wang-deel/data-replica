{{ config(
    materialized = "view",
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

select

    -- IDs
    _row as id_row,

    -- Strings
    issue,
    description,
    current_shift_manager,
    priority,
    reporter,
    amount_of_users_affected,
    zendesk_links,
    coalesce(nullif(split_part(zendesk_links, '/tickets/', 2),''),nullif(split_part(zendesk_links, '/requests/', 2),'')) as zendesk_ticket_link,

    -- Numerics


    -- Booleans
    troubleshooting_done_ as is_troubleshooting_done,

    -- Dates
    date::date as created_date

    -- Timestamps


    -- Semi-structured data


from
     {{ source('zendesk_support', 'zendesk_issue_reporting_slack_channel') }}

