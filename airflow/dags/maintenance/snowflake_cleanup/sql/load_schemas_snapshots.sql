{% from 'vars.jinja' import warehouse_, role_,
snowflake_snapshot_schemas_tbl with context %}
{% set warehouse_ = warehouse_ | default("placeholder") %}
{% set snowflake_snapshot_schemas_tbl = snowflake_snapshot_schemas_tbl | default("placeholder") %}
{% set name_list = ti.xcom_pull(
    task_ids = "load_snapshots.load_databases"
) | default("placeholder") %}
{% set role_ = role_ | default("placeholder") %}

use role {{ role_ }};
use warehouse {{ warehouse_ }};
{% for item in name_list %}
insert into
    {{ snowflake_snapshot_schemas_tbl }}
    (
        catalog_name,
        schema_name,
        schema_owner,
        is_transient,
        is_managed_access,
        retention_time,
        default_character_set_catalog,
        default_character_set_schema,
        default_character_set_name,
        sql_path,
        created,
        last_altered,
        COMMENT,
        run_id,
        run_timestamp
    )
select
    "CATALOG_NAME",
    "SCHEMA_NAME",
    "SCHEMA_OWNER",
    "IS_TRANSIENT",
    "IS_MANAGED_ACCESS",
    "RETENTION_TIME",
    "DEFAULT_CHARACTER_SET_CATALOG",
    "DEFAULT_CHARACTER_SET_SCHEMA",
    "DEFAULT_CHARACTER_SET_NAME",
    "SQL_PATH",
    "CREATED",
    "LAST_ALTERED",
    "COMMENT",
    '{{run_id}}',
    current_timestamp
from
    {{ item ['NAME'] }}.information_schema.schemata;
{% endfor %}
