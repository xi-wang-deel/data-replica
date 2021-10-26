{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "jira",
    tags = ["jira"]
)}}


    select jsp.issue_id,
           jsp.sprint_id,
           jsp.sprint_start_date,
           jsp.sprint_end_date,
           jsp.sprint_new_name as sprint_name,
           jsp.board_name,
           jsp.is_last_sprint,
           jsp.issue_type,
           jsp.issue_sprint_status,
           jsp.bug_discovered_on,
           jsp.epic_name,
           jsp.has_code_changes,
           jsp.team_handling,
           jsp.story_points
    from {{ ref('jira_sprints_history') }} as jsp


