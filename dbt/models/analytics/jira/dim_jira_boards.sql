{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "jira",
    tags = ["jira"]
) }}

select
    issue_id,
    board_id,
    board_name,
    board_type
from {{ ref('jira_boards') }}