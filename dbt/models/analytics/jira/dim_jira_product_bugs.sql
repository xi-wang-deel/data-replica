{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "jira",
    tags = ["jira"]
) }}


select
    issue_id,
    created_at,
    bug_type
from {{ ref('jira_product_bugs') }}
where bug_type is not null
