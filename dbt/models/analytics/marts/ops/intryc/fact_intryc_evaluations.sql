-- fact_intryc_evaluations.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ['hourly']
) }}

with intryc_evaluations as (--CTE to get users details
    select *
    from
        {{ ref('int_intryc_evaluations') }}
),

org_chart_relationships as (--CTE to get users TLs details
    select *
    from
        {{ ref('int_deel_hr_deel_org_chart') }}
),

final as (
    select
    --Primary Key
        ev.evaluation_id,

        -- IDs
        ev.intryc_ticket_id,
        ev.zendesk_ticket_id,

        -- Strings
        ev.evaluation_status,
        ev.scorecard_name,
        ev.workload_name,
        ev.reason,
        ev.evaluation_comment,
        ev.evaluator_name,
        ev.evaluator_email,
        ev.reviewee_name,
        ev.reviewee_email,
        ev.sampling_rule_name,
        ev.category_name,
        ev.completed_evaluation_status,
        ev.conversation_type,
        org.department as reviewee_department,
        org.manager_deel_work_email as reviewee_direct_manager_email,
        org.manager_name as reviewee_direct_manager_name,
        ev.pod_affiliation,
        ev.agent_age,
        ev.agent_cohort,
        ev.agent_cohort_starting_flag,
        ev.evaluation_product_question_comment,
        ev.evaluation_process_question_comment,
        ev.evaluation_infra_question_comment,
        ev.evaluation_knowledge_question_comment,
        ev.evaluation_qa_question_comment,
        ev.evaluation_other_question_comment,
        ev.dispute_evaluator_email,
        ev.dispute_resolved_by_email,

        -- Numerics
        ev.scorecard_pass_rate,
        ev.score,
        ev.evaluation_duration_in_seconds,

        -- Booleans
        ev.is_passed,
        ev.is_evaluation_disputed,

        -- Dates

        -- Timestamps
        ev.created_at,
        ev.updated_at,
        ev.completed_at,
        ev.zd_ticket_solved_at

    -- Semi-structured data

    from
        intryc_evaluations as ev
        left join org_chart_relationships as org
            on ev.reviewee_email = org.deel_work_email
)

select *
from final
