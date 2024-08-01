{{ config(
    materialized = 'incremental',
    transient = false,
    schema = "playvox",
    tags = ["playvox"],
    unique_key = "distinct_key_column",
    on_schema_change = "append_new_columns"
) }}

-- Force dbt to run dims first
-- noqa: disable=L045
with dummy as (
    select 1 as v
    from
        {{ ref('playvox_api__scorecards_sections') }}
        inner join {{ ref('playvox_api__scorecards_questions') }} on 1 != 1
        inner join {{ ref('playvox_api__scorecards_feedback') }} on 1 != 1
        inner join {{ ref('playvox_api__scorecards_answers') }} on 1 != 1
        inner join {{ ref('playvox_api__custom_fields') }} on 1 != 1
    where 1 != 1
)

select distinct
    nullif(_id, '') as scorecard_id,
    nullif(site_id, '') as site_id,
    nullif(name, '') as name,
    nullif(created_at_readable, '') as created_at_readable,
    nullif(last_evaluation_readable, '') as last_evaluation_readable,
    nullif(pre_check_answers, '')::boolean as pre_check_answers,
    nullif(reference_required, '')::boolean as reference_required,
    nullif(status, '') as status,
    nullif(effectiveness_goal, '')::decimal(5, 2) as effectiveness_goal,
    nullif(type, '') as type,
    nullif(max_score, '')::decimal(5, 2) as max_score,
    nullif(cloned_from, '') as cloned_from,
    nullif(total_questions, '')::int as total_questions,
    nullif(reference_name, '') as reference_name,

    nullif(description, '') as description,
    nullif(checkbox_threshold, '')::int as checkbox_threshold,
    nullif(created_by, '') as created_by,
    nullif(evaluations_scheduled, '') as evaluations_scheduled,
    nullif(last_evaluation, '')::timestamp_tz as last_evaluation,
    nullif(target, '')::int as target,

    nullif(two_steps_approval, '')::boolean as has_two_steps_approval,
    nullif(updated_at_readable, '') as updated_at_readable,
    parse_json(replace(nullif(team_ids, ''), 'None', 'null')) as team_ids,
    parse_json(replace(nullif(custom_fields, ''), 'None', 'null')) as custom_fields,
    parse_json(replace(nullif(custom_reports, ''), 'None', 'null')) as custom_reports,
    nullif(created_at, '')::timestamp_tz as created_at,
    nullif(updated_at, '')::timestamp_tz as updated_at,
    platform_type as platform,
    {{ dbt_utils.generate_surrogate_key(['scorecard_id', 'platform']) }} as distinct_key_column
from
    {{ source('api', 'playvox_scorecards') }}
