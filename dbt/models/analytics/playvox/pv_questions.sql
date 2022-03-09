{{ config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "playvox",
    tags = ["playvox"]
) }}

select
    pe.zendesk_ticket_id,
    pe.evaluation_id,
    es.section_id,
    es.name as section_name,
    es.max_score as section_max_score,
    ea.question_id,
    eq.description as question_name,
    eq.max_score as question_max_score,
    eq.tip as question_remediation_tip,
    ea.value as question_score,
    ea.feedback as question_feedback,
    ea.comment as question_comment,
    sa.label as question_label
from
    {{ ref('playvox_evaluations') }} as pe
left join {{ ref('playvox_evaluations_answers') }} as ea
    on ea.evaluation_id = pe.evaluation_id
left join {{ ref('playvox_scorecards_sections') }} as es
    on es.section_id = ea.section_id
left join {{ ref('playvox_scorecards_questions') }} as eq
    on eq.section_id = es.section_id
    and eq.question_id = ea.question_id
left join {{ ref('playvox_scorecards_answers') }} as sa
    on eq.section_id = sa.section_id
    and eq.question_id = sa.question_id
    and ea.answer_id = sa.answer_id
