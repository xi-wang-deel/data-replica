{{ config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "playvox",
    tags = ["playvox"]
) }}

select
    ef.evaluation_id,
    ef.answer_id,
    sf.value
from
    {{ ref('playvox_evaluation_feedback') }} as ef
left join {{ ref('playvox_scorecards_feedback') }} as sf
    on ef.value = sf.option_id
