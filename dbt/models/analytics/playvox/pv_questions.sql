{{ config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "playvox",
    tags = ["playvox"]
) }}

with feedback_aggregated_by_question as (
    select
        ef.evaluation_id,
        sf.scorecard_id,
        ef.answer_id,
        array_agg(distinct sf.value) as question_feedback
    from
        {{ ref('playvox_evaluation_feedback') }} as ef
    left join {{ ref('playvox_scorecards_feedback') }} as sf
        on ef.value = sf.option_id
        and ef.feedback_id = sf.feedback_id
        and ef.platform = sf.platform
    where ef.platform = 'deel'
    group by 1,2,3
)

select
    {{ dbt_utils.surrogate_key(['pe.evaluation_id', 'ea.question_id']) }} as question_key,
    pe.zendesk_ticket_id,
    pe.evaluation_id,
    es.scorecard_id,
    es.section_id,
    es.name as section_name,
    es.max_score as section_max_score,
    ea.question_id,
    ea.answer_id,
    eq.description as question_name,
    eq.max_score as question_max_score,
    eq.tip as question_remediation_tip,
    ea.value as question_score,
    ea.comment as question_comment,
    sa.label as question_label,
    array_to_string(sc.question_feedback, ', ') as question_feedback
from
    {{ ref('playvox_evaluations') }} as pe
left join {{ ref('playvox_evaluations_answers') }} as ea
    on ea.evaluation_id = pe.evaluation_id
    and ea.platform = pe.platform
left join {{ ref('playvox_scorecards_sections') }} as es
    on es.section_id = ea.section_id
    and es.platform = pe.platform
left join {{ ref('playvox_scorecards_questions') }} as eq
    on eq.section_id = es.section_id
    and eq.scorecard_id = es.scorecard_id
    and eq.question_id = ea.question_id
    and eq.platform = pe.platform
left join {{ ref('playvox_scorecards_answers') }} as sa
    on eq.section_id = sa.section_id
    and eq.question_id = sa.question_id
    and eq.scorecard_id = sa.scorecard_id
    and ea.answer_id = sa.answer_id
    and sa.platform = pe.platform
left join feedback_aggregated_by_question as sc
    on pe.evaluation_id = sc.evaluation_id
    and ea.answer_id = sc.answer_id
    and sc.scorecard_id = sa.scorecard_id
where pe.platform = 'deel'