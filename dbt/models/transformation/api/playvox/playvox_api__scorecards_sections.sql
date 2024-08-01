{{ config(
    materialized = 'incremental',
    transient = false,
    schema = "playvox",
    tags = ["playvox"],
    unique_key = "scorecard_section_key",
    on_schema_change = "append_new_columns"
) }}

select distinct
    nullif(_id, '') as section_id,
    nullif(scorecard_id, '') as scorecard_id,
    nullif(type, '') as type,
    nullif(max_score, '')::decimal(5, 2) as max_score,
    nullif(weight, '')::decimal(5, 2) as weight,
    nullif(name, '') as name,
    current_timestamp as db_updated_at,
    platform_type as platform,
    {{ dbt_utils.generate_surrogate_key(['section_id', 'scorecard_id', 'platform']) }} as scorecard_section_key
from
    {{ source('api', 'playvox_scorecards_sections') }}
