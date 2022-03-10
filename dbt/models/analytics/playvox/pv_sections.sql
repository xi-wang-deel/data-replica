{{ config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "playvox",
    tags = ["playvox"]
) }}

select
    pvq.zendesk_ticket_id,
    pvq.evaluation_id,
    pvq.section_id,
    pvq.section_name,
    pvq.section_max_score,
    sum(pvq.question_score) as section_overall_score,
    round(nullif(sum(pvq.question_score),0.001) / pvq.section_max_score, 2) as section_performance_percentage
from
    {{ ref('pv_questions') }} as pvq
group by 1,2,3,4,5


