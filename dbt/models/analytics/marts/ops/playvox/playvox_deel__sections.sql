{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "playvox",
    tags = ["playvox"],
    persist_docs={"relation": true, "columns": true}
) }}

select
    -- IDs
    sect.section_key,
    sect.evaluation_id,
    sect.scorecard_id,
    sect.section_id,

    -- Strings

    sect.section_name,
    sect.section_aggregated_feedback,

    -- Numerics
    sect.section_max_score,
    sect.section_overall_score,
    sect.section_performance_percentage

    -- Booleans

    -- Dates

    -- Timestamps

    -- Semi-structured data

from
    {{ ref('int_playvox_deel__sections') }} as sect
