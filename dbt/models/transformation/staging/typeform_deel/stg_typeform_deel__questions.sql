-- stg_typeform_deel__questions

{{ config(
    materialized = 'view',
    schema = 'typeform_deel',
    tags = ['daily']
) }}

select
    survey_id,
    survey_title,
    survey_type,
    created_at,
    published_at,
    parsed_survey_fields
from {{ ref('typeform_questions') }}
