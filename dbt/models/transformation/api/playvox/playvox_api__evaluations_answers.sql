{{ config(
    materialized = 'incremental',
    transient = false,
    schema = 'playvox',
    tags = ['playvox'],
    unique_key = 'answer_key',
    on_schema_change = 'append_new_columns'
) }}

select distinct
    nullif(answer_id, '') as answer_id,
    evaluation_id,
    section_id,
    question_id,
    nullif(answer_type, '') as answer_type,
    nullif(value, '')::float as value,
    nullif(comment, '') as comment,
    nullif(feedback, '') as feedback,
    current_timestamp as db_updated_at,
    platform_type as platform,
    {{ dbt_utils.generate_surrogate_key(['answer_id', 'evaluation_id', 'section_id', 'question_id', 'platform']) }} as answer_key
from
    {{ source('api', 'playvox_evaluations_sections_answers') }}
