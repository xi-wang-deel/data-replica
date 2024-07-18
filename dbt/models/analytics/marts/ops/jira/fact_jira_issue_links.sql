-- fact_jira_issue_links

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "jira",
    tags = ["jira"],
) }}

with issue_links as (
    select *
    from {{ ref('stg_jira_deel__issue_link') }}
),

issues as (
    select *
    from {{ ref('int_jira_deel__issues') }}

),

final as (
    select
        -- IDs
        issue_links.unique_key,
        issue_links.issue_id,
        issue_links.related_issue_id,

        -- Strings
        issue_links.relationship,
        issues.issue_key as related_issue_key,
        issues.issue_summary as related_issue_summary,
        issues.project_key as related_issue_project_key

        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        -- Semi-structured data
    from issue_links
        left join issues
            on issue_links.related_issue_id = issues.issue_id
)

select *
from final
