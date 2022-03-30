{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
)}}

select
    ticket_id,
    issue_id as jira_issue_id,
    issue_key as jira_issue_key,
    created_at as jira_link_created_at,
    updated_at as jira_link_updated_at
from
     {{ ref('zd_jira_links_snapshot') }}
where dbt_valid_to is null
