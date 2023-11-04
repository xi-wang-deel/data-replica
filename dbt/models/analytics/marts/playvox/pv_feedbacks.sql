{{ config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "playvox",
    tags = ["playvox"],
    persist_docs={"relation": true, "columns": true}
) }}

select
    {{ dbt_utils.surrogate_key(['ef.evaluation_id', 'ef.answer_id' , 'ef.feedback_id', 'sf.value']) }} as feedback_key,
    ef.feedback_id,
    ef.evaluation_id,
    ef.answer_id,
    sf.value
from
    {{ ref('playvox_api__evaluations_feedback') }} as ef
    left join {{ ref('playvox_api__scorecards_feedback') }} as sf
        on
            ef.value = sf.option_id
            and ef.feedback_id = sf.feedback_id
            and ef.platform = sf.platform
