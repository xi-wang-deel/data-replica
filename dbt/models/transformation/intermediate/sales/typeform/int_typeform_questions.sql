-- int_typeform_questions.sql

{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['daily']
) }}

with flattened_survey_data as (
    select
        sd.survey_id,
        sd.survey_title,
        field.value:id::string as question_id,
        field.value:title::string as question_title,
        parse_json(field.value:properties) as question_details
    from {{ ref('stg_typeform_deel__questions') }} as sd,
        lateral flatten(input => sd.parsed_survey_fields) as field
),

extracted_multiple_choice as (
    select
        fsd.survey_id,
        fsd.survey_title,
        fsd.question_id,
        fsd.question_title,
        choice.value:id::string as question_choice_id,
        choice.value:title::string as question_choice_title
    from flattened_survey_data as fsd,
        lateral flatten(input => fsd.question_details) as field,
        lateral flatten(input => try_parse_json(field.value)) as choice
    where question_choice_id is not null
),

final as (
    select
        survey_id,
        survey_title,
        question_id,
        question_title,
        null as question_choice_id,
        null as question_choice_title
    from flattened_survey_data where question_id not in (select distinct question_id from extracted_multiple_choice)

    union all

    select * from extracted_multiple_choice
)

select
    *,
    {{ dbt_utils.generate_surrogate_key(['survey_id', 'question_id', 'question_choice_id']) }} as unique_key
from final
