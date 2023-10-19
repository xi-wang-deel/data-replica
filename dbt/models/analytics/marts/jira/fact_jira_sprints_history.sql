-- fact_jira_sprints_history.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "jira",
    tags = ["jira"],
    persist_docs={"relation": true, "columns": true}
) }}


select distinct
    spr_h.sprint_history_pk_id,
    spr_h.issue_id,
    spr_h.sprint_id,
    spr_h.sprint_start_date,
    spr_h.sprint_end_date,
    spr_h.sprint_name,
    spr_h.sprint_name_or_current,
    spr_h.sprint_goal,
    spr_h.is_last_sprint,
    spr_h.issue_sprint_status_closed,
    spr_h.issue_sprint_status_open,
    spr_h.issue_sprint_status_created,
    spr_h.diff_to_newest_sprint,
    spr_h.issue_added_during_sprint

from
    {{ ref('int_jira_deel__sprints_history') }} as spr_h
