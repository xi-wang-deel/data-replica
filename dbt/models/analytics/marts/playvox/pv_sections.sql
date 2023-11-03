{{ config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "playvox",
    tags = ["playvox"],
    persist_docs={"relation": true, "columns": true}
) }}

select
    {{ dbt_utils.surrogate_key(['pvq.evaluation_id', 'pvq.section_id']) }} as section_key,
    pvq.zendesk_ticket_id,
    pvq.evaluation_id,
    pvq.scorecard_id,
    pvq.section_id,
    pvq.section_name,
    pvq.section_max_score,
    sum(pvq.question_score) as section_overall_score,
    round(nullif(sum(pvq.question_score), 0.001) / pvq.section_max_score, 2) as section_performance_percentage,
    array_to_string(array_agg(pvq.question_feedback), ', ') as section_feedback
from
    {{ ref('pv_questions') }} as pvq
group by 1, 2, 3, 4, 5, 6, 7
