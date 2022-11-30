{{ config(
    materialized = 'table',
    schema = 'success',
    unique_key = 'unique_record_id',
    tags = ['hourly', 'success']
) }}

with base as (
    select *
    from {{ ref('cs_csat_typeform_base') }}
),

surveys as (
    select *
    from {{ ref('cs_csat_typeform_surveys') }}
),

final as (
    select
        b.unique_record_id,
        b.survey_id,
        b.question_id,
        b.answer_id,
        b.profile_id,
        b.organization_id,
        b.endpoint,
        b.question_order_numeric,
        b.obm_email,
        b.csm_email,
        b.assignee_email,
        b.assignee_type,
        b.profile_email,
        b.survey_type,
        s.survey_score,
        b.question_title,
        b.question_category,
        b.answer_type,
        b.answer_type_category,
        b.answer_value,
        b.answer_value_text,
        b.answer_value_numeric,
        s.survey_score_numeric,
        b.is_last_submission,
        b.is_last_platform_rating,
        b.submitted_at,
        b.updated_at
    from
        base as b
        left join surveys as s
            on s.survey_id = b.survey_id
)

select *
from final
