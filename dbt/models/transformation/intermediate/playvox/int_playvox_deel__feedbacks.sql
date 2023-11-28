{{ config(
    materialized = "table",
    schema = "playvox",
    tags = ["playvox"]
) }}

select
    --Primary Key
    {{ dbt_utils.generate_surrogate_key(['ef.evaluation_id', 'ef.answer_id' , 'ef.feedback_id', 'sf.value']) }} as feedback_key,

    -- IDs
    ef.feedback_id,
    ef.evaluation_id,
    ef.answer_id,

    -- Strings
    sf.value

    -- Numerics
    -- Booleans
    -- Dates
    -- Timestamps
    -- Semi-structured data




from
    {{ ref('stg_playvox_deel__evaluations_feedback') }} as ef
    left join {{ ref('stg_playvox_deel__scorecards_feedback') }} as sf
        on
            ef.value = sf.option_id
            and ef.feedback_id = sf.feedback_id
            and ef.platform = sf.platform
