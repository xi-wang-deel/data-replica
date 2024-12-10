-- typeform_questions.sql
{{ config(
    materialized = 'view',
    transient = false,
    schema = 'api_typeform',
    tags = ['typeform']
) }}

select
    -- IDs
    id as survey_id,

    -- STRINGS
    title as survey_title,
    type as survey_type,

    -- Timestamps
    created_at,
    published_at,

    -- JSON
    parse_json(fields) as parsed_survey_fields
from {{ source('api','typeform_questions') }}
