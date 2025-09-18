-- int_playvox_deel__sections.sql

{{
config(
    materialized = 'table',
    schema = 'ops',
    tags = ['playvox'],
    enabled = false
) }}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['pvq.evaluation_id', 'pvq.section_id']) }} as section_key,
        pvq.zendesk_ticket_id,
        pvq.evaluation_id,
        pvq.scorecard_id,
        pvq.section_id,
        pvq.section_name,
        pvq.section_max_score,
        sum(pvq.question_score) as section_overall_score,
        round(nullif(sum(pvq.question_score), 0.001) / nullif(pvq.section_max_score, 0), 2) as section_performance_percentage,
        array_to_string(array_agg(pvq.question_feedback), ', ') as section_aggregated_feedback
    from
        {{ ref('int_playvox_deel__questions') }} as pvq
    group by 1, 2, 3, 4, 5, 6, 7
)

select
    --Primary Key
    section_key,

    -- IDs
    zendesk_ticket_id,
    evaluation_id,
    scorecard_id,
    section_id,

    -- Strings
    section_name,
    nullif(section_aggregated_feedback, '') as section_aggregated_feedback,

    -- Numerics
    section_max_score,
    section_overall_score,
    section_performance_percentage

    -- Booleans

    -- Dates

    -- Timestamps

    -- Semi-structured data

from
    final
