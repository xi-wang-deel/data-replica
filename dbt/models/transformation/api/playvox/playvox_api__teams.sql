{{ config(
    materialized = 'incremental',
    transient = false,
    schema = "playvox",
    tags = ["playvox"],
    unique_key = "distinct_key_column",
    on_schema_change = "append_new_columns"
) }}

-- noqa: disable=L059
select
    nullif(_id, '') as team_id,
    parse_json(replace(nullif(team_leader_id, ''), 'None', 'null')) as team_leader_id,
    nullif(site_id, '') as site_id,
    nullif(name, '') as name,
    nullif(description, '') as description,
    nullif(created_by, '') as created_by,
    nullif(status, '') as status,
    nullif(created_at_readable, '') as created_at_readable,
    nullif(updated_at_readable, '') as updated_at_readable,
    nullif(total_users, '')::int as total_users,
    nullif("DEFAULT", '')::boolean as is_default,
    parse_json(replace(nullif(users, ''), 'None', 'null')) as users,
    nullif(created_at, '')::timestamp_tz as created_at,
    nullif(updated_at, '')::timestamp_tz as updated_at,
    current_timestamp as db_updated_at,
    platform_type as platform,
    {{ dbt_utils.generate_surrogate_key(['team_id', 'platform']) }} as distinct_key_column
from
    {{ source('api', 'playvox_teams') }}
