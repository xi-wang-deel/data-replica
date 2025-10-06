-- int_intryc_evaluations.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
) }}

with
intryc_evaluations as ( -- CTE to get intryc evaluations
    select *
    from {{ ref('stg_intryc_deel__evaluations') }}
),

zd_users as (--CTE to get users details
    select *
    from {{ ref('int_zendesk_support_deel__users') }}
),

zd_tickets as (--CTE to get ticket details
    select *
    from {{ ref('int_zendesk_support_deel__tickets') }}
),

intryc_disputes as ( -- CTE to get intryc disputes
    select *
    from {{ ref('stg_intryc_deel__disputes') }}
),

evaluations_general_feedback as ( -- CTE to get intryc evaluations general feedback
    select
        evaluation_id,
        max(case when criterion_name = 'Product' then question_comment end) as evaluation_product_question_comment,
        max(case when criterion_name = 'Process' then question_comment end) as evaluation_process_question_comment,
        max(case when criterion_name = 'Infrastructure (A&A)' then question_comment end) as evaluation_infra_question_comment,
        max(case when criterion_name = 'Knowledge' then question_comment end) as evaluation_knowledge_question_comment,
        max(case when criterion_name = 'QA Data' then question_comment end) as evaluation_qa_question_comment,
        max(case when criterion_name = 'Other' then question_comment end) as evaluation_other_question_comment
    from
        {{ ref('stg_intryc_deel__evaluations_questions_scores') }}
    where criterion_group in ('QA Data Capture', 'Flywheel Question')
    group by evaluation_id
),

final as (
    select
    --Primary Key
        ev.evaluation_id,

        -- IDs
        ev.intryc_ticket_id,
        ev.zendesk_ticket_id,
        zdu.user_id::string as reviewee_zendesk_user_id,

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
        zdu.support_team_lead,
        zdu.pod_affiliation,
        zdu.user_age as agent_age,
        zdu.agent_cohort,
        zdu.agent_cohort_starting_flag,
        egf.evaluation_product_question_comment,
        egf.evaluation_process_question_comment,
        egf.evaluation_infra_question_comment,
        egf.evaluation_knowledge_question_comment,
        egf.evaluation_qa_question_comment,
        egf.evaluation_other_question_comment,
        id.evaluator_email as dispute_evaluator_email,
        id.resolved_by_email as dispute_resolved_by_email,

        -- Numerics
        ev.scorecard_pass_rate,
        ev.score,
        ev.evaluation_duration_in_seconds,

        -- Booleans
        ev.is_passed,
        iff(id.dispute_id is not null, true, false) as is_evaluation_disputed,

        -- Dates

        -- Timestamps
        ev.created_at,
        ev.updated_at,
        ev.completed_at,
        zt.solved_at as zd_ticket_solved_at

    -- Semi-structured data

    from
        intryc_evaluations as ev
        left join zd_users as zdu
            on ev.reviewee_email = zdu.email
        left join evaluations_general_feedback as egf
            on ev.evaluation_id = egf.evaluation_id
        left join zd_tickets as zt
            on ev.zendesk_ticket_id = zt.ticket_id
        left join intryc_disputes as id
            on ev.evaluation_id = id.evaluation_id
)

select *
from final
