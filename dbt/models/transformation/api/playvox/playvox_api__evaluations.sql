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
        {{ ref('playvox_api__evaluations_answers') }}
        inner join {{ ref('playvox_api__evaluations_sections') }} on 1 != 1
        inner join {{ ref('playvox_api__evaluations_feedback') }} on 1 != 1
        inner join {{ ref('playvox_api__custom_fields') }} on 1 != 1
    where 1 != 1
)

select distinct
    _id as evaluation_id,
    try_cast(reference as int) as zendesk_ticket_id,
    right(reference, charindex('/', reverse(reference)) - 1) as jira_issue_key_id,
    nullif(workload_id, '') as workload_id,
    nullif(monitor_id, '') as monitor_id,
    parse_json(replace(nullif(calibration_id, ''), 'None', 'null')) as calibration_id,
    parse_json(replace(nullif(collaborator_ids, ''), 'None', 'null')) as collaborator_ids,
    parse_json(replace(nullif(subscriber_ids, ''), 'None', 'null')) as subscriber_ids,
    nullif(agent_id, '') as agent_id,
    nullif(team_leader_id, '') as team_leader_id,
    nullif(site_id, '') as site_id,
    nullif(team_id, '') as team_id,
    nullif(scorecard_id, '') as scorecard_id,
    nullif(interaction_id, '') as interaction_id,
    nullif(date_created, '')::timestamp_tz as date_created,
    nullif(evaluation_time, '')::int as evaluation_time,
    nullif(score_avg, '')::float as score_avg,
    nullif(event_subtype, '') as event_subtype,
    iff(migrated = 'true', true, false) as migrated,
    nullif(sequence, '')::int as sequence,
    nullif(status, '') as status,
    nullif(schedule_date, '') as schedule_date,
    parse_json(replace(nullif(rules_applied, ''), 'None', 'null')) as rules_applied,
    iff(passed = 'true', true, false) as passed,
    nullif(feedback, '') as feedback,
    parse_json(replace(nullif(attachments, ''), 'None', 'null')) as attachments,
    nullif(event_type, '') as event_type,
    parse_json(replace(nullif(sections, ''), 'None', 'null')) as sections,
    parse_json(replace(nullif(comments, ''), 'None', 'null')) as comments,
    nullif(total_errors, '') as total_errors,
    nullif(score, '')::float as score,
    nullif(type, '') as type,
    nullif(agent_agree, '')::timestamp_tz as agent_agree,
    nullif(created_at, '')::timestamp_tz as created_at,
    nullif(updated_at, '')::timestamp_tz as updated_at,
    current_timestamp as db_updated_at,
    reference,
    platform_type as platform,
    {{ dbt_utils.generate_surrogate_key(['evaluation_id', 'platform']) }} as distinct_key_column
from
    {{ source('api', 'playvox_evaluations') }}
