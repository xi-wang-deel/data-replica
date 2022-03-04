{{ config(
    materialized = "incremental",
    schema = "playvox",
    tags = ["playxov_api"],
    unique_key = "user_id",
    on_schema_change = "append_new_columns"
) }}

select distinct
    _id as user_id,
    ent_id,
    site_id,
    name,
    last_name,
    username,
    email,
    created_by,
    type,
    status,
    lang,
    tz,
    last_login_date::timestamp_tz as last_login_date,
    light as is_light,
    founder as is_founder,
    strtok_to_array(regexp_replace(replace(nullif(roles, ''), '''', ''), '\\[|\\]', ''), ',') as roles,
    integrations,
    created_at::timestamp_tz as created_at,
    updated_at::timestamp_tz as updated_at,
    current_timestamp as db_updated_at
from
    {{ source('api', 'playvox_users') }}