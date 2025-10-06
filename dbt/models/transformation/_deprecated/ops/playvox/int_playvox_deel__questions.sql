-- int_playvox_deel__questions.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['playvox'],
    enabled = false
) }}

with feedback_aggregated_by_question as (
    select
        ef.evaluation_id,
        ef.section_id,
        ef.question_id,
        sf.scorecard_id,
        ef.answer_id,
        array_agg(distinct sf.value) as question_feedback
    from
        {{ ref('stg_playvox_deel__evaluations_feedback') }} as ef
        left join {{ ref('stg_playvox_deel__scorecards_feedback') }} as sf
            on
                ef.value = sf.option_id
                and ef.feedback_id = sf.feedback_id
                and ef.platform = sf.platform
    --where ef.platform = 'deel'
    group by 1, 2, 3, 4, 5
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['pe.evaluation_id', 'ea.answer_id', 'ea.question_id']) }} as question_key,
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
        {{ ref('stg_playvox_deel__evaluations') }} as pe
        left join {{ ref('stg_playvox_deel__scorecards') }} as scd
            on
                pe.scorecard_id = scd.scorecard_id
                and pe.platform = scd.platform
        left join {{ ref('stg_playvox_deel__scorecards_sections') }} as es
            on
                scd.scorecard_id = es.scorecard_id
                and pe.platform = es.platform
        left join {{ ref('stg_playvox_deel__evaluations_answers') }} as ea
            on
                pe.evaluation_id = ea.evaluation_id
                and es.section_id = ea.section_id
                and pe.platform = ea.platform
        left join {{ ref('stg_playvox_deel__scorecards_questions') }} as eq
            on
                es.section_id = eq.section_id
                and es.scorecard_id = eq.scorecard_id
                and ea.question_id = eq.question_id
                and pe.platform = eq.platform
        left join {{ ref('stg_playvox_deel__scorecards_answers') }} as sa
            on
                eq.section_id = sa.section_id
                and eq.question_id = sa.question_id
                and eq.scorecard_id = sa.scorecard_id
                and ea.answer_id = sa.answer_id
                and pe.platform = sa.platform
        left join feedback_aggregated_by_question as sc
            on
                pe.evaluation_id = sc.evaluation_id
                and ea.answer_id = sc.answer_id
                and sa.section_id = sc.section_id
                and sa.question_id = sc.question_id
                and sa.scorecard_id = sc.scorecard_id
    where
        eq.scorecard_question_key is not null
        and eq.description not in (
            'Saved Spot',
            'Did the agent proactively offer and encourage the user to complete a CSAT survey at the end of the interaction? - ONLY FOR SOLVED TICKETS',--noqa
            'Did the agent use the appropriate professional tone and language?',
            'Did the agent close the ticket in a timely manner?',
            'Did the agent respond to the user in a timely manner?',
            'Could the resolution time for this ticket have been shorter?'
        )
)

select distinct
    --Primary Key
    question_key,

    -- IDs
    zendesk_ticket_id,
    evaluation_id,
    scorecard_id,
    section_id,
    question_id,
    answer_id,

    -- Strings
    section_name,
    iff(
        question_name
        = 'Did the agent correctly select the root cause, reference the appropriate OD article accurately, and choose the right employee country when necessary?',--noqa
        'Did the agent correctly select the root cause and choose the right employee country when necessary?', question_name
    ) as question_name,
    question_remediation_tip,
    question_comment,
    question_label,
    question_feedback,

    -- Numerics
    section_max_score,
    question_max_score,
    question_score

    -- Booleans
    -- Dates
    -- Timestamps
    -- Semi-structured data

from
    final
