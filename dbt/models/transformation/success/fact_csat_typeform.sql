{{ config(
    materialized = 'table',
    schema = 'success',
    unique_key = 'unique_record_id',
    tags = ['hourly', 'success']
) }}

with int_cs_csat_typeform as (
    select *
    from {{ ref('int_csat_typeform') }}
),

int_cs_csat_typeform_surveys as (
    select *
    from {{ ref('int_csat_typeform_surveys') }}
),

final as (
    select
        -- IDs
        cct.unique_record_id,
        cct.organization_id,
        cct.profile_id,
        cct.survey_id,
        cct.question_id,
        cct.answer_id,
        cct.endpoint,

        -- Strings
        cct.profile_email,
        cct.obm_email,
        cct.csm_email,
        cct.manager_email,
        cct.manager_type,
        cct.survey_type,
        ccts.survey_score,
        cct.question_title,
        cct.question_category,
        cct.answer_type,
        cct.answer_type_category,
        cct.answer_value,
        cct.answer_value_text,

        -- Numerics
        cct.answer_value_numeric,
        cct.question_order,
        ccts.survey_score_numeric,

        -- Booleans
        cct.is_last_submission,
        cct.is_last_platform_rating,

        -- Dates

        -- Timestamps
        cct.submitted_at,
        cct.updated_at

        -- JSON
    from
        int_cs_csat_typeform as cct
        left join int_cs_csat_typeform_surveys as ccts
            on ccts.survey_id = cct.survey_id
)

select *
from final
