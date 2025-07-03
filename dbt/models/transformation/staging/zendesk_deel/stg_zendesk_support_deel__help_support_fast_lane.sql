-- stg_zendesk_support_deel__help_support_fast_lane

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with final as (
    select

        -- IDs
        fl._row::number as id_row,

        -- Strings
        fl.requester,
        case
            when fl.department = 'N/A - from Zendesk' then 'Support'
            when fl.department = 'N/A - from JIRA' then 'L2 Ops'
            else fl.department
        end as requester_department,
        fl.reason_for_fast_lane,
        case
            when fl.reason_for_fast_lane = 'Company Trust' then 'Company Trust'
            else 'Fast Lane'
        end as support_category,
        fl.zendesk_link,
        coalesce(nullif(split_part(fl.zendesk_link, '/tickets/', 2), ''), nullif(split_part(fl.zendesk_link, '/requests/', 2), ''))
            as zendesk_ticket_link,
        fl.jira_link,
        split_part(fl.jira_link, '/browse/', 2) as jira_issue_link,
        fl.jira_assignee,
        fl.customers_email as customer_email,
        fl.contract_link as admin_contract_link,
        fl.issue_description,
        fl.approver,
        fl.company_trust_source,
        fl.company_trust_main_issue_driver,
        fl.reviews_team_approval_status,
        fl.rca,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        nullif(fl.time, '')::timestamp as created_time,
        nullif(nullif(fl.approval_time, 'NA'), '')::timestamp as approval_time

        -- Semi-structured data

    from {{ source('google_sheets_inhouse_ingestion', 'help_support_fast_lane') }} as fl
)

select *
from final
