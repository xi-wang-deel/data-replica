{{ config(
    materialized = "incremental",
    schema = "playvox",
    tags = ["playxov_api_evaluations"],
    unique_key = "section_id || '-' || evaluation_id",
    on_schema_change = "append_new_columns"
) }}

select
    _id as section_id,
    evaluation_id,
    nullif(type_fail, '') as type_fail,
    iff(passed = 'true', true, false) as passed,
    nullif(comment, '') as comment,
    score::float as score,
    current_timestamp as db_updated_at
from
    {{ source('api', 'playvox_sections') }}