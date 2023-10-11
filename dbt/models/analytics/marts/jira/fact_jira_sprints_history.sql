-- fact_jira_sprints_history.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "jira",
    tags = ["jira"],
    persist_docs={"relation": true, "columns": true}
) }}


select distinct
    jsp.sprint_history_pk_id,
    jsp.issue_id,
    jsp.sprint_id,
    jsp.sprint_start_date,
    jsp.sprint_end_date,
    jsp.sprint_name,
    jsp.sprint_name_or_current,
    jsp.sprint_goal,
    jsp.is_last_sprint,
    jsp.issue_sprint_status_closed,
    jsp.issue_sprint_status_open,
    jsp.issue_sprint_status_created,
    jsp.diff_to_newest_sprint,
    jsp.issue_added_during_sprint

from
    {{ ref('int_jira_deel__sprints_history') }} as jsp


