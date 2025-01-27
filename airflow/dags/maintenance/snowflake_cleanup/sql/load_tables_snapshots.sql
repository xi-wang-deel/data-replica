{% from 'vars.jinja' import warehouse_, role_,
snowflake_snapshot_tables_tbl with context %}
{% set warehouse_ = warehouse_ | default("placeholder") %}
{% set snowflake_snapshot_tables_tbl = snowflake_snapshot_tables_tbl | default("placeholder") %}
{% set name_list = ti.xcom_pull(
    task_ids = "load_snapshots.load_databases"
) | default("placeholder") %}
{% set role_ = role_ | default("placeholder") %}

use role {{ role_ }};
use warehouse {{ warehouse_ }};
{% for item in name_list %}
insert into
    {{ snowflake_snapshot_tables_tbl }}
    (
        table_catalog,
        table_schema,
        table_name,
        table_owner,
        table_type,
        is_transient,
        clustering_key,
        row_count,
        bytes,
        retention_time,
        self_referencing_column_name,
        reference_generation,
        user_defined_type_catalog,
        user_defined_type_schema,
        user_defined_type_name,
        is_insertable_into,
        is_typed,
        commit_action,
        created,
        last_altered,
        last_ddl,
        last_ddl_by,
        auto_clustering_on,
        COMMENT,
        is_temporary,
        is_iceberg,
        is_dynamic,
        is_immutable,
        run_id,
        run_timestamp
    )
select
    "TABLE_CATALOG",
    "TABLE_SCHEMA",
    "TABLE_NAME",
    "TABLE_OWNER",
    "TABLE_TYPE",
    "IS_TRANSIENT",
    "CLUSTERING_KEY",
    "ROW_COUNT",
    "BYTES",
    "RETENTION_TIME",
    "SELF_REFERENCING_COLUMN_NAME",
    "REFERENCE_GENERATION",
    "USER_DEFINED_TYPE_CATALOG",
    "USER_DEFINED_TYPE_SCHEMA",
    "USER_DEFINED_TYPE_NAME",
    "IS_INSERTABLE_INTO",
    "IS_TYPED",
    "COMMIT_ACTION",
    "CREATED",
    "LAST_ALTERED",
    "LAST_DDL",
    "LAST_DDL_BY",
    "AUTO_CLUSTERING_ON",
    "COMMENT",
    "IS_TEMPORARY",
    "IS_ICEBERG",
    "IS_DYNAMIC",
    "IS_IMMUTABLE",
    '{{run_id}}',
    current_timestamp
from
    {{ item ['NAME'] }}.information_schema.tables;
{% endfor %}
