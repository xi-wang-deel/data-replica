{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "jira",
    tags = ["jira"]
)}}

select
    ji.*
from {{ ref('jira_issues') }} ji

