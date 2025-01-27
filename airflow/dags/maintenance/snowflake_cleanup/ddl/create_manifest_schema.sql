{% from 'vars.jinja' import warehouse_, manifest_metadata_tbl, manifest_nodes_tbl, manifest_sources_tbl, manifest_docs_tbl, manifest_groups_tbl, manifest_disabled_tbl, manifest_parent_map_tbl, manifest_child_map_tbl, manifest_group_map_tbl with context %}
{% from 'vars.jinja' import file_format, stage_, api_schema, url_, s3_int, role_ with context %}

{% set warehouse_ = warehouse_ | default("placeholder") %}
{% set role_ = role_ | default("placeholder") %}
{% set manifest_metadata_tbl = manifest_metadata_tbl | default("placeholder") %}
{% set manifest_nodes_tbl = manifest_nodes_tbl | default("placeholder") %}
{% set manifest_sources_tbl = manifest_sources_tbl | default("placeholder") %}
{% set manifest_docs_tbl = manifest_docs_tbl | default("placeholder") %}
{% set manifest_groups_tbl = manifest_groups_tbl | default("placeholder") %}
{% set manifest_disabled_tbl = manifest_disabled_tbl | default("placeholder") %}
{% set manifest_parent_map_tbl = manifest_parent_map_tbl | default("placeholder") %}
{% set manifest_child_map_tbl = manifest_child_map_tbl | default("placeholder") %}
{% set manifest_group_map_tbl = manifest_group_map_tbl | default("placeholder") %}
{% set file_format = file_format | default("placeholder") %}
{% set stage_ = stage_ | default("placeholder") %}
{% set api_schema = api_schema | default("placeholder") %}
{% set url_ = url_ | default("placeholder") %}
{% set s3_int = s3_int | default("placeholder") %}


use role {{ role_ }};
use warehouse {{ warehouse_ }};

use schema {{ api_schema }};

CREATE FILE FORMAT if not exists {{ file_format }}
  TYPE = json
  date_format = 'YYYY-MM-DD'
  COMPRESSION = none;

create stage if not exists {{ stage_ }}
    url = {{ url_ }}
    file_format = {{ file_format }}
    storage_integration = {{ s3_int }}
    ;

create table if not exists {{ manifest_metadata_tbl }}
(
    invocation_id varchar,
    user_id varchar,
    project_id varchar,
    project_name varchar,
    adapter_type varchar,
    dbt_schema_version varchar,
    dbt_version varchar,
    env varchar,
    generated_at varchar,
    metadata_filename varchar,
    run_id varchar,
    run_timestamp timestamp_ltz
)
cluster by (invocation_id, run_timestamp::date)
;

create table if not exists {{ manifest_nodes_tbl }}
(
    unique_record_id varchar,
    unique_id varchar,
    invocation_id varchar,
    original_file_path varchar,
    name varchar,
    resource_type varchar,
    "group" varchar,
    description varchar,
    database varchar,
    schema varchar,
    compiled_sql varchar,
    created_at varchar,
    tags varchar,
    sources varchar,
    config varchar,
    meta varchar,
    columns varchar,
    depends_on varchar,
    metadata_filename varchar,
    run_id varchar,
    run_timestamp timestamp_ltz
)
cluster by (invocation_id, run_timestamp::date)
;

create table if not exists {{ manifest_sources_tbl }}
(
    unique_record_id varchar,
    unique_id varchar,
    invocation_id varchar,
    source_name varchar,
    source_description varchar,
    database varchar,
    schema varchar,
    created_at varchar,
    freshness varchar,
    metadata_filename varchar,
    run_id varchar,
    run_timestamp timestamp_ltz
)
cluster by (invocation_id, run_timestamp::date)
;

create table if not exists {{ manifest_docs_tbl }}
(
    unique_record_id varchar,
    unique_id varchar,
    invocation_id varchar,
    name varchar,
    resource_type varchar,
    original_file_path varchar,
    block_contents varchar,
    metadata_filename varchar,
    run_id varchar,
    run_timestamp timestamp_ltz
)
cluster by (invocation_id, run_timestamp::date)
;

create table if not exists {{ manifest_groups_tbl }}
(
    unique_record_id varchar,
    group_id varchar,
    invocation_id varchar,
    name varchar,
    resource_type varchar,
    path varchar,
    owner varchar,
    metadata_filename varchar,
    run_id varchar,
    run_timestamp timestamp_ltz
)
cluster by (invocation_id, run_timestamp::date)
;

create table if not exists {{ manifest_disabled_tbl }}
(
    unique_record_id varchar,
    unique_id varchar,
    invocation_id varchar,
    "group" varchar,
    original_file_path varchar,
    name varchar,
    resource_type varchar,
    enabled varchar,
    created_at varchar,
    tags varchar,
    config varchar,
    meta varchar,
    metadata_filename varchar,
    run_id varchar,
    run_timestamp timestamp_ltz
)
cluster by (invocation_id, run_timestamp::date)
;

create table if not exists {{ manifest_parent_map_tbl }}
(
    unique_record_id varchar,
    node_id varchar,
    parent_node_id varchar,
    invocation_id varchar,
    metadata_filename varchar,
    run_id varchar,
    run_timestamp timestamp_ltz
)
cluster by (invocation_id, run_timestamp::date)
;

create table if not exists {{ manifest_child_map_tbl }}
(
    unique_record_id varchar,
    node_id varchar,
    child_node_id varchar,
    invocation_id varchar,
    metadata_filename varchar,
    run_id varchar,
    run_timestamp timestamp_ltz
)
cluster by (invocation_id, run_timestamp::date)
;


create table if not exists {{ manifest_group_map_tbl }}
(
    unique_record_id varchar,
    group_id varchar,
    node_id varchar,
    invocation_id varchar,
    metadata_filename varchar,
    run_id varchar,
    run_timestamp timestamp_ltz
)
cluster by (invocation_id, run_timestamp::date)
;