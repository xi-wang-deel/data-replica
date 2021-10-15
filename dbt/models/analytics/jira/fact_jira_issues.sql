{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "jira",
    tags = ["jira"]
)}}

select 
    issue_id,
    created_at,
    resolved_at,
    issue_key,
    resolution,
    project_key,
    project_name,
    priority,
    status_category,
    status_name,
    issue_type
from {{ ref('jira_issues') }}
