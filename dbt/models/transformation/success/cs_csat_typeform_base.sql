{{ config(
    materialized = "table",
    schema = "success",
    tags = ["hourly", "success"]
) }}

select
    tad.unique_record_id,
    tad.response_id as survey_id,
    dtq.endpoint,
    dtq.question_id,
    dtq.title as question_title,
    tad.answer_field_ref as answer_id,
    tad.answer_field_type as answer_type,
    tad.type as answer_type_category,
    tad.value as answer_value,
    tad.survey_type,
    tad.hidden_obm_email as obm_email,
    tad.hidden_csm_email as csm_email,
    replace(tad.hidden_org_id,',','') as organization_id,
    replace(tad.hidden_user_id,',','') as user_id,
    coalesce(nullif(tad.hidden_user_email,''),nullif(tad.hidden_email,'')) as user_email,
    tad.submitted_at,
    tad.updated_at
from {{ ref('typeform_api_data') }} tad
    left join {{ ref('dim_typeform_questions') }} dtq
        on dtq.question_id = tad.answer_field_id
where tad.hidden_adhoc != '1'
