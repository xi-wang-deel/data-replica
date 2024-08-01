{{ config(
    materialized = 'incremental',
    transient = false,
    schema = "playvox",
    tags = ["playvox"],
    unique_key = "distinct_key_column",
    on_schema_change = "append_new_columns"
) }}

select distinct
    nullif(_id, '') as workload_id,
    nullif(entity_id, '') as entity_id,
    nullif(ent_id, '') as ent_id,
    nullif(site_id, '') as site_id,
    nullif(connector_id, '') as connector_id,
    nullif(name, '') as name,
    nullif(status, '') as status,
    nullif(type, '') as type,
    nullif(days, '')::int as days,
    nullif(entity_type, '') as entity_type,
    nullif(limit, '')::boolean as has_limit,
    nullif(created_by, '') as created_by,
    parse_json(replace(nullif(created_by_info, ''), 'None', 'null')) as created_by_info,
    parse_json(replace(nullif(schedule, ''), 'None', 'null')) as schedule,
    parse_json(replace(nullif(pull_data, ''), 'None', 'null')) as pull_data,
    parse_json(replace(nullif(sampling, ''), 'None', 'null')) as sampling,
    parse_json(replace(nullif(custom_setup, ''), 'None', 'null')) as custom_setup,
    parse_json(replace(nullif(bg_process, ''), 'None', 'null')) as bg_process,
    parse_json(replace(nullif(users, ''), 'None', 'null')) as users,
    nullif(created_at, '')::timestamp_tz as created_at,
    nullif(updated_at, '')::timestamp_tz as updated_at,
    current_timestamp as db_updated_at,
    platform_type as platform,
    {{ dbt_utils.generate_surrogate_key(['workload_id', 'platform']) }} as distinct_key_column
from
    {{ source('api', 'playvox_workloads') }}
