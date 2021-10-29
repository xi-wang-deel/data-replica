{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "jira",
    tags = ["jira"]
)}}


    select distinct
           jsp.sprint_history_pk_id,
           jsp.issue_id,
           jsp.sprint_id,
           jsp.sprint_start_date,
           jsp.sprint_end_date,
           jsp.sprint_new_name as sprint_name,
           jsp.board_name,
           jsp.is_last_sprint,
           jsp.issue_sprint_status_closed,
           jsp.issue_sprint_status_open,
           jsp.issue_sprint_status_created
    from {{ ref('jira_sprints_history') }} as jsp


