-- stg_jira_deel__issue_type

{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

with final as (
    select
        -- IDs
        id,

        -- Strings
        name,
        case
            when lower(name) in ('sub-task', 'subtask') then 'Subtask'
            else name
        end as issue_type,
        case
            when issue_type ilike '%TechOps%' and issue_type not in ('TechOps - Deposit Refunds')
                then 'TechOps - Product Bug Reporting & Technical Operations Request'
            when issue_type like any ('%EX%', '%HRX%')
                then 'Employee Experience Service Desk'
            when issue_type ilike '%Fintech%' and issue_type not ilike ('%FinTech - FinCrime%')
                then 'Fintech Service Desk'
            when issue_type ilike '%FinTech - FinCrime%'
                then 'FinCrime Service Desk'
            when issue_type ilike '%Core Operations%' or issue_type in ('TechOps - Deposit Refunds')
                then 'Core Operations Service Desk'
            when issue_type ilike '%Expansion Operations%'
                then 'Expansion Operations Service Desk'
            when issue_type ilike '%Legal - %' and issue_type != 'Legal - GDPR, Privacy and Compliance'
                then 'Legal Service Desk'
            when issue_type = 'Legal - GDPR, Privacy and Compliance'
                then 'Data Privacy Service Desk'
            when issue_type ilike '%Immigration and Mobility%'
                then 'Immigration and Mobility Service Desk'
            when issue_type = 'Mobility Sales'
                then 'Mobility Sales Service Desk'
            when issue_type ilike '%Customer Success %'
                then 'Customer Success Service Desk'
            when issue_type ilike '%Finance %'
                then 'Finance Service Desk'
            when issue_type ilike '%RevOps - %'
                then 'RevOps Service Desk'
            when issue_type ilike '%Legal Corp - %'
                then 'Legal Corp Service Desk'
            when issue_type = 'Credit Control - Credit Control'
                then 'Credit Control Service Desk'
        end as ops_sd_subcategory,
        description,
        subtask,

        -- Timestamps
        flow_published_at as _fivetran_synced,
        flow_published_at as _record_synced_at

    from {{ source('jira_stream', 'issue_types') }}
    where id is not null
)

select *
from final
