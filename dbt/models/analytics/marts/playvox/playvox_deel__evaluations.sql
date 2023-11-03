{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "playvox",
    tags = ["playvox"],
    persist_docs={"relation": true, "columns": true}
) }}

select
    -- IDs
    eval.zendesk_ticket_id,
    eval.jira_issue_key_id,

    -- Strings
    eval.agent,
    eval.support_team_lead,
    eval.pod_affiliation,
    eval.team_leader,
    eval.team_name,
    eval.evaluator,
    eval.workload_name,
    eval.deel_department,
    eval.scorecard_name,
    sect.section_name,
    sect.section_feedback,
    quest.question_name,
    quest.question_remediation_tip,
    quest.question_feedback,
    quest.question_comment,
    quest.question_label,
    feedb.value as feedback,

    -- Numerics
    eval.agent_age,
    eval.points,
    eval.qa_score,
    eval.scorecard_goal,
    eval.total_errors,
    sect.section_max_score,
    sect.section_overall_score,
    sect.section_performance_percentage,
    quest.question_score,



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
    left join {{ ref('int_playvox_deel__sections') }} as sect
        on
            eval.evaluation_id = sect.evaluation_id
            and eval.scorecard_id = sect.scorecard_id
    left join {{ ref('int_playvox_deel__questions') }} as quest
        on
            sect.evaluation_id = quest.evaluation_id
            and sect.scorecard_id = quest.scorecard_id
            and sect.section_id = quest.section_id
    left join {{ ref('int_playvox_deel__feedbacks') }} as feedb
        on
            quest.evaluation_id = feedb.evaluation_id
            and quest.answer_id = feedb.answer_id
