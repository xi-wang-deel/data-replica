{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "jira",
    tags = ["jira"]
)}}

select
    ji.issue_id,
    ji.created_at,
    ji.resolved_at,
    ji.issue_key,
    ji.resolution,
    ji.project_key,
    ji.project_name,
    ji.user_name,
    ji.priority,
    ji.status_category,
    ji.status_name,
    ji.issue_type
from {{ ref('jira_issues') }} ji

