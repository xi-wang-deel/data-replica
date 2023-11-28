{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "playvox",
    tags = ["playvox"],
    persist_docs={"relation": true, "columns": true}
) }}

select
    -- IDs
    quest.question_key,
    quest.evaluation_id,
    quest.scorecard_id,
    quest.section_id,

    -- Strings
    quest.question_name,
    quest.question_remediation_tip,
    quest.question_feedback,
    quest.question_comment,
    quest.question_label,
    feedb.value as feedback,

    -- Numerics
    quest.question_score,
    quest.question_max_score



    -- Booleans

    -- Dates

    -- Timestamps

    -- Semi-structured data

from
    {{ ref('int_playvox_deel__questions') }} as quest
    left join {{ ref('int_playvox_deel__feedbacks') }} as feedb
        on
            quest.evaluation_id = feedb.evaluation_id
            and quest.answer_id = feedb.answer_id
