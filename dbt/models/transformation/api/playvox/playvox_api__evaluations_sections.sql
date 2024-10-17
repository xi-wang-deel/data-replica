{{ config(
    materialized = 'incremental',
    transient = false,
    schema = 'playvox',
    tags = ['playvox'],
    unique_key = 'section_key',
    on_schema_change = 'append_new_columns'
) }}

select distinct
    _id as section_id,
    evaluation_id,
    nullif(type_fail, '') as type_fail,
    iff(passed = 'true', true, false) as passed,
    nullif(comment, '') as comment,
    score::float as score,
    current_timestamp as db_updated_at,
    platform_type as platform,
    {{ dbt_utils.generate_surrogate_key(['evaluation_id', 'section_id', 'platform']) }} as section_key
from
    {{ source('api', 'playvox_evaluations_sections') }}
