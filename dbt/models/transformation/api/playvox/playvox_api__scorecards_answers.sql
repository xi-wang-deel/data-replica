{{ config(
    materialized = 'incremental',
    transient = false,
    schema = "playvox",
    tags = ["playvox"],
    unique_key = "scorecard_answer_key",
    on_schema_change = "append_new_columns"
) }}

select distinct
    nullif(_id, '') as answer_id,
    nullif(scorecard_id, '') as scorecard_id,
    nullif(question_id, '') as question_id,
    nullif(section_id, '') as section_id,
    nullif(format, '') as format,
    nullif(type, '') as type,
    nullif(value, '')::decimal(5, 2) as value,
    parse_json(replace(nullif(feedback, ''), 'None', 'null')) as feedback,
    nullif(group_fail, '')::boolean as is_group_fail,
    nullif(label, '') as label,
    current_timestamp as db_updated_at,
    platform_type as platform,
    {{ dbt_utils.generate_surrogate_key(['scorecard_id', 'answer_id', 'platform']) }} as scorecard_answer_key
from
    {{ source('api', 'playvox_scorecards_sections_questions_answers') }}
