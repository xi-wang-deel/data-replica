-- fact_intryc_questions_scores.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'intryc',
    tags = ['intryc']
) }}

with final as (
    select
    --Primary Key
        evaluation_score_id,

        -- IDs
        evaluation_id,

        -- Strings
        criterion_name,
        criterion_group,
        question_mode,
        selected_rating_name,
        question_comment,

        -- Numerics
        question_score,
        max_question_score,

        -- Booleans
        is_required,
        is_rating_skipped

    -- Dates
    -- Timestamps

    -- Semi-structured data

    from
        {{ ref('stg_intryc_deel__evaluations_questions_scores') }}
)

select *
from final
