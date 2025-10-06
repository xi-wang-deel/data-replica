{{ config(
    materialized = 'incremental',
    transient = false,
    schema = 'playvox',
    tags = ['playvox'],
    unique_key = 'workload_key',
    on_schema_change = 'append_new_columns'
) }}

-- Force dbt to run dims first
-- noqa: disable=L045
with dummy as (
    select 1 as v
    from
        {{ ref('playvox_api__assignment_skipped') }}
        inner join {{ ref('playvox_api__assignment_interactions') }} on 1 != 1
    where 1 != 1
)

select distinct
    nullif(_id, '') as workload_assignment_id,
    nullif(user_id, '') as user_id,
    nullif(workload_id, '') as workload_id,
    nullif(site_id, '') as site_id,
    nullif(ent_id, '') as ent_id,
    parse_json(replace(nullif(reassigned_from, ''), 'None', 'null')) as reassigned_from,
    nullif(created_at_readable, '') as created_at_readable,
    nullif(updated_at_readable, '') as updated_at_readable,
    nullif(status, '') as status,
    nullif(type, '') as type,
    nullif(workload, '')::decimal(5, 2) as workload,
    nullif(progress, '')::decimal(5, 2) as progress,
    nullif(total_expected, '')::int as total_expected,
    nullif(total_expected_interactions, '')::int as total_expected_interactions,
    nullif(total_assigned, '')::int as total_assigned,
    nullif(total_assigned_interactions, '')::int as total_assigned_interactions,
    nullif(goal, '')::int as goal,
    nullif(completed, '')::int as completed,
    parse_json(replace(nullif(custom_data, ''), 'None', 'null')) as custom_data,
    nullif(created_at, '')::timestamp_tz as created_at,
    nullif(updated_at, '')::timestamp_tz as updated_at,
    current_timestamp as db_updated_at,
    platform_type as platform,
    {{ dbt_utils.generate_surrogate_key(['workload_assignment_id', 'user_id', 'platform']) }} as workload_key
from
    {{ source('api', 'playvox_assignments') }}
