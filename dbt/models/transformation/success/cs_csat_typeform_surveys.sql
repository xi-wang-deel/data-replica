{{ config(
    materialized = "table",
    schema = "success",
    tags = ["hourly", "success"]
) }}

with base as ( -- create manual labeling of order - TEMP solution - need column in source table.
    select
        *,
        case
            when question_id = 'WQVFiPfuokdg' then 1
            when question_id = 'ACAO5L92cTA8' then 2
            when question_id = 'ZvlZQVWyRJMB' then 3
            when question_id = '9ZDA5hlt8sFq' then 4
            when question_id = 'f3VMW8jTgp2X' then 1
            when question_id = 'ChPgBYzfv8gO' then 2
            when question_id = 'QVZtKBcGSeUa' then 3
            when question_id = 'ccvliKwoUVhP' then 4
            when question_id = 'vqwz8NfBUhnE' then 1
            when question_id = 'b9wlppkhVAlu' then 2
            when question_id = 'BdoL19Dq0oYr' then 3
            when question_id = 'zdyE5QW7MNlo' then 4
            when question_id = 'Zrt9KN63bO1n' then 5
        end as num_order,
        'q' || num_order as question_order, -- create questions to PIVOT by
        'a' || num_order as answer_order -- create answers to PIVOT by
    from
        {{ ref('cs_csat_typeform_base') }}
),

transformed_base as ( -- remove the custom order column - ONLY keep question and answer orders
    select
        survey_id,
        survey_type,
        organization_id,
        obm_email,
        csm_email,
        user_id,
        user_email,
        question_order,
        question_title,
        answer_order,
        answer_value,
        submitted_at
    from base
),

results_pivot as ( -- PIVOT by BOTH - answer and question order fields
    select
        survey_id,
        survey_type,
        organization_id,
        obm_email,
        csm_email,
        user_id,
        user_email,
        submitted_at,
        max(q1) as question1, -- create fields for question and answer 1-5
        max(a1) as answer1,
        max(q2) as question2,
        max(a2) as answer2,
        max(q3) as question3,
        max(a3) as answer3,
        max(q4) as question4,
        max(a4) as answer4,
        max(q5) as question5,
        max(a5) as answer5
    from transformed_base
           pivot(max(answer_value) for answer_order in ('a1', 'a2', 'a3', 'a4', 'a5')) as a
           pivot(max(question_title) for question_order in ('q1', 'q2', 'q3', 'q4', 'q5')) as q
         (survey_id, survey_type, organization_id, obm_email, csm_email, user_id, user_email, submitted_at, a1, a2, a3, a4, a5, q1, q2, q3, q4, q5)
    group by 1, 2, 3, 4, 5, 6, 7, 8
),


results_logic_base as ( -- implement logic for survey scores on base level.
    select
        survey_id,
        survey_type,
        answer_id,
        answer_value,
        case
            when (question_id = 'WQVFiPfuokdg' and answer_value <= 3) or (question_id = 'ACAO5L92cTA8' and answer_value <= 3) then 'Scale CSAT (-)'
            when (question_id = 'WQVFiPfuokdg' and answer_value > 3) or (question_id = 'ACAO5L92cTA8' and answer_value > 3) then 'Scale CSAT (+)'
        end as scale_score,
        case
            when (question_id = 'f3VMW8jTgp2X' and answer_value <= 3) or (question_id = 'ChPgBYzfv8gO' and answer_value <= 3) then 'CSM CSAT (-)'
            when (question_id = 'f3VMW8jTgp2X' and answer_value > 3) or (question_id = 'ChPgBYzfv8gO' and answer_value > 3) then 'CSM CSAT (+)'
        end as csm_score,
        case
            when (question_id = 'vqwz8NfBUhnE' and answer_value <= 3) or (question_id = 'b9wlppkhVAlu' and answer_value <= 3) or (question_id = 'BdoL19Dq0oYr' and answer_value <= 3) then 'OBM CSAT (-)'
            when (question_id = 'vqwz8NfBUhnE' and answer_value > 3) or (question_id = 'b9wlppkhVAlu' and answer_value > 3) or (question_id = 'BdoL19Dq0oYr' and answer_value > 3) then 'OBM CSAT (+)'
        end as obm_score,
        coalesce(scale_score, csm_score, obm_score) as survey_score
    from
        base

),

results_logic_aggregation as ( -- create aggregation for survey results - take max value as we utilize strings
    select
        survey_id,
        max(survey_score) as survey_score
    from results_logic_base
    group by 1
)


-- final join for PIVOT table and survey score - join by survey id
select
    rp.survey_id,
    rp.survey_type,
    rp.organization_id,
    rp.obm_email,
    rp.csm_email,
    rp.user_id,
    rp.user_email,
    rla.survey_score,
    rp.question1,
    rp.answer1,
    rp.question2,
    rp.answer2,
    rp.question3,
    rp.answer3,
    rp.question4,
    rp.answer4,
    rp.question5,
    rp.answer5,
    rp.submitted_at
from results_pivot rp
    left join results_logic_aggregation rla
        on rla.survey_id = rp.survey_id
