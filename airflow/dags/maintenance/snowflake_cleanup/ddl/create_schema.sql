{% from 'vars.jinja' import warehouse_, role_, archive_db, monitoring_schema, snowflake_snapshot_tables_tbl with context %}
{% from 'vars.jinja' import snowflake_snapshot_schemas_tbl, snowflake_snapshot_databases_tbl with context %}
{% from 'vars.jinja' import snowflake_snapshot_tables_view, snowflake_snapshot_schemas_view, snowflake_snapshot_databases_view with context %}

{% set warehouse_ = warehouse_ | default("placeholder") %}
{% set role_ = role_ | default("placeholder") %}
{% set archive_db = archive_db | default("placeholder") %}
{% set monitoring_schema = monitoring_schema | default("placeholder") %}
{% set snowflake_snapshot_tables_tbl = snowflake_snapshot_tables_tbl | default("placeholder") %}
{% set snowflake_snapshot_schemas_tbl = snowflake_snapshot_schemas_tbl | default("placeholder") %}
{% set snowflake_snapshot_databases_tbl = snowflake_snapshot_databases_tbl | default("placeholder") %}
{% set snowflake_snapshot_schemas_view = snowflake_snapshot_schemas_view | default("placeholder") %}
{% set snowflake_snapshot_tables_view = snowflake_snapshot_tables_view | default("placeholder") %}
{% set snowflake_snapshot_databases_view = snowflake_snapshot_databases_view | default("placeholder") %}


use role {{ role_ }};
use warehouse {{ warehouse_ }};

create table if not exists {{ snowflake_snapshot_tables_tbl }}
(
    table_catalog varchar,
    table_schema varchar,
    table_name varchar,
    table_owner varchar,
    table_type varchar,
    is_transient varchar,
    clustering_key varchar,
    row_count number,
    bytes number,
    retention_time number,
    self_referencing_column_name varchar,
    reference_generation varchar,
    user_defined_type_catalog varchar,
    user_defined_type_schema varchar,
    user_defined_type_name varchar,
    is_insertable_into varchar,
    is_typed varchar,
    commit_action varchar,
    created timestamp_ltz,
    last_altered timestamp_ltz,
    last_ddl timestamp_ltz,
    last_ddl_by varchar,
    auto_clustering_on varchar,
    comment varchar,
    is_temporary varchar,
    is_iceberg varchar,
    is_dynamic varchar,
    is_immutable varchar,
    run_id varchar,
    run_timestamp timestamp_ltz
)
cluster by (table_name, run_timestamp::date);

create or replace view {{ snowflake_snapshot_tables_view }} as
with cte_latest_timestamp as (
    select max(run_timestamp) as run_timestamp from {{ snowflake_snapshot_tables_tbl }}
),
cte_latest_run_id as (
    select max(run_id) as run_id from {{ snowflake_snapshot_tables_tbl }}
    where run_timestamp = (select run_timestamp from cte_latest_timestamp)
)
select *
from {{ snowflake_snapshot_tables_tbl }}
where run_id = (select run_id from cte_latest_run_id)
qualify row_number() over (partition by table_name order by run_timestamp) = 1
;


create table if not exists {{ snowflake_snapshot_schemas_tbl }}
(
    catalog_name varchar,
    schema_name varchar,
    schema_owner varchar,
    is_transient varchar,
    is_managed_access varchar,
    retention_time varchar,
    default_character_set_catalog varchar,
    default_character_set_schema varchar,
    default_character_set_name varchar,
    sql_path varchar,
    created timestamp_ltz,
    last_altered timestamp_ltz,
    comment varchar,
    run_id varchar,
    run_timestamp timestamp_ltz
)
cluster by (schema_name, run_timestamp::date);

create or replace view {{ snowflake_snapshot_schemas_view }} as
select *
from {{ snowflake_snapshot_schemas_tbl }}
where run_timestamp = (select max(run_timestamp) from {{ snowflake_snapshot_schemas_tbl }});


create table if not exists {{ snowflake_snapshot_databases_tbl }}
(
    created_on varchar,
    name varchar,
    is_default varchar,
    is_current varchar,
    origin varchar,
    owner varchar,
    comment varchar,
    options varchar,
    retention_time varchar,
    kind varchar,
    budget varchar,
    owner_role_type varchar,
    run_id varchar,
    run_timestamp timestamp_ltz
)
cluster by (name, run_timestamp::date);

create or replace view {{ snowflake_snapshot_databases_view }} as
select *
from {{ snowflake_snapshot_databases_tbl }}
where run_timestamp = (select max(run_timestamp) from {{ snowflake_snapshot_databases_tbl }});
