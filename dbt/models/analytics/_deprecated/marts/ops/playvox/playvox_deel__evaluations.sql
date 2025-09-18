--playvox_deel__evaluations.sql
{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "ops",
    tags = ["playvox"],
    enabled = false
) }}

select
    -- IDs
    eval.evaluation_id,
    eval.scorecard_id,
    eval.zendesk_ticket_id,
    eval.jira_issue_key_id,

    -- Strings
    eval.agent,
    eval.user_status,
    eval.support_team_lead,
    eval.pod_affiliation,
    eval.team_leader,
    eval.team_name,
    eval.evaluator,
    eval.platform,
    eval.evaluation_link,
    eval.workload_name,
    eval.deel_department,
    eval.scorecard_name,
    eval.feedback as evaluation_general_feedback,

    -- Numerics
    eval.agent_age,
    eval.points,
    eval.qa_score,
    eval.scorecard_goal,
    eval.total_errors,



    -- Booleans
    eval.is_goal_achieved,
    eval.is_evaluation_signed,
    eval.is_qa_scorecard,


    -- Dates
    eval.agent_cohort,
    eval.agent_cohort_flag,
    eval.agent_cohort_starting_flag,


    -- Timestamps
    eval.evaluation_time,
    eval.evaluation_date,
    eval.evaluation_updated_date,
    eval.signed_date

    -- Semi-structured data

from
    {{ ref('int_playvox_deel__evaluations') }} as eval
