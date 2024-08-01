{{ config(
    materialized = 'incremental',
    transient = false,
    schema = "playvox",
    tags = ["playvox"],
    unique_key = "scorecard_question_key",
    on_schema_change = "append_new_columns"
) }}

select distinct
    nullif(_id, '') as question_id,
    nullif(section_id, '') as section_id,
    nullif(scorecard_id, '') as scorecard_id,
    nullif(group_id, '') as group_id,
    nullif(description, '') as description,
    nullif(type, '') as type,
    nullif(max_score, '')::decimal(5, 2) as max_score,
    nullif(tip, '') as tip,
    nullif(step, '')::decimal(5, 2) as step,
    nullif(component, '') as component,
    current_timestamp as db_updated_at,
    platform_type as platform,
    {{ dbt_utils.generate_surrogate_key(['scorecard_id', 'question_id', 'platform']) }} as scorecard_question_key
from
    {{ source('api', 'playvox_scorecards_sections_questions') }}
