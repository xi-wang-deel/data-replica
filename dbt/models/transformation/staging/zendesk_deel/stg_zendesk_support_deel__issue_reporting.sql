-- stg_zendesk_support_deel__issue_reporting.sql

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with final as ( -- noqa: RPS
    select
        "_ROW" as id_row,
        "ISSUE" as issue_,
        "DESCRIPTION" as description,
        current_shift_manager,
        priority,
        reporter,
        amount_of_users_affected,
        zendesk_links,
        coalesce(nullif(split_part(zendesk_links, '/tickets/', 2), ''), nullif(split_part(zendesk_links, '/requests/', 2), '')) as zendesk_ticket_link,
        troubleshooting_done_ as is_troubleshooting_done,
        date::date as created_date
    from {{ source('zendesk_support', 'zendesk_issue_reporting_slack_channel') }}
)

select *
from final
