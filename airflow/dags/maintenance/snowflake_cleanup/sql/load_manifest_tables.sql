{% from 'vars.jinja' import warehouse_, api_schema, role_, manifest_metadata_tbl, manifest_nodes_tbl, manifest_sources_tbl, manifest_docs_tbl, manifest_groups_tbl, manifest_disabled_tbl, manifest_parent_map_tbl, manifest_child_map_tbl, manifest_group_map_tbl with context %}

{% set warehouse_ = warehouse_ | default("placeholder") %}
{% set manifest_metadata_tbl = manifest_metadata_tbl | default("placeholder") %}
{% set manifest_nodes_tbl = manifest_nodes_tbl | default("placeholder") %}
{% set manifest_sources_tbl = manifest_sources_tbl | default("placeholder") %}
{% set manifest_docs_tbl = manifest_docs_tbl | default("placeholder") %}
{% set manifest_groups_tbl = manifest_groups_tbl | default("placeholder") %}
{% set manifest_disabled_tbl = manifest_disabled_tbl | default("placeholder") %}
{% set manifest_parent_map_tbl = manifest_parent_map_tbl | default("placeholder") %}
{% set manifest_child_map_tbl = manifest_child_map_tbl | default("placeholder") %}
{% set manifest_group_map_tbl = manifest_group_map_tbl | default("placeholder") %}
{% set role_ = role_ | default("placeholder") %}
{% set api_schema = api_schema | default("placeholder") %}

use role {{ role_ }};
use warehouse {{ warehouse_ }};
use schema {{ api_schema }};

-------------------------------metadata-----------------------------------

create or replace temp table {{ manifest_metadata_tbl }}_temp like {{ manifest_metadata_tbl }};

insert into {{ manifest_metadata_tbl }}_temp
(
    invocation_id,
    user_id,
    project_id,
    project_name,
    adapter_type,
    dbt_schema_version,
    dbt_version,
    env,
    generated_at,
    metadata_filename,
    run_id,
    run_timestamp 
)
    select
        $1:invocation_id::varchar as invocation_id,
        $1:user_id::varchar as user_id,
        $1:project_id::varchar as project_id,
        $1:project_name::varchar as project_name,
        $1:adapter_type::varchar as adapter_type,
        $1:dbt_schema_version::varchar as dbt_schema_version,
        $1:dbt_version::varchar as dbt_version,
        $1:env::varchar as env,
        $1:generated_at::varchar as generated_at,
        metadata$filename as metadata_filename,
        '{{ run_id }}' as run_id,
        current_timestamp as run_timestamp
    from @s3_stage_manifest (pattern => '.*metadata.json')
;

begin transaction;

delete from {{ manifest_metadata_tbl }}
where invocation_id in (select invocation_id from {{ manifest_metadata_tbl }}_temp);

insert into {{ manifest_metadata_tbl }}
(
    invocation_id,
    user_id,
    project_id,
    project_name,
    adapter_type,
    dbt_schema_version,
    dbt_version,
    env,
    generated_at,
    metadata_filename,
    run_id,
    run_timestamp 
)
    select
        invocation_id,
        user_id,
        project_id,
        project_name,
        adapter_type,
        dbt_schema_version,
        dbt_version,
        env,
        generated_at,
        metadata_filename,
        run_id,
        run_timestamp
    from {{ manifest_metadata_tbl }}_temp
;

commit;

-------------------------------nodes-----------------------------------

create or replace temp table {{ manifest_nodes_tbl }}_temp like {{ manifest_nodes_tbl }};

insert into {{ manifest_nodes_tbl }}_temp
(
    unique_id,
    invocation_id,
    original_file_path,
    name,
    resource_type,
    "group",
    description,
    database,
    schema,
    compiled_sql,
    created_at,
    tags,
    sources,
    config,
    meta,
    columns,
    depends_on,
    metadata_filename,
    run_id,
    run_timestamp,
    unique_record_id
)
    select
        $1:unique_id::varchar as unique_id,
        $1:invocation_id::varchar as invocation_id,
        $1:original_file_path::varchar as original_file_path,
        $1:name::varchar as name,
        $1:resource_type::varchar as resource_type,
        $1:group::varchar as "group",
        $1:description::varchar as description,
        $1:database::varchar as database,
        $1:schema::varchar as schema,
        $1:compiled_sql::varchar as compiled_sql,
        $1:created_at::varchar as created_at,
        $1:tags::varchar as tags,
        $1:sources::varchar as sources,
        $1:config::varchar as config,
        $1:meta::varchar as meta,
        $1:columns::varchar as columns,
        $1:depends_on::varchar as depends_on,
        metadata$filename as metadata_filename,
        '{{ run_id }}' as run_id,
        current_timestamp as run_timestamp,
        unique_id || '||' || invocation_id as unique_record_id
    from @s3_stage_manifest (pattern => '.*nodes.json')
;

begin transaction;

delete from {{ manifest_nodes_tbl }}
where unique_record_id in (select unique_record_id from {{ manifest_nodes_tbl }}_temp);

insert into {{ manifest_nodes_tbl }}
(
    unique_id,
    invocation_id,
    original_file_path,
    name,
    resource_type,
    "group",
    description,
    database,
    schema,
    compiled_sql,
    created_at,
    tags,
    sources,
    config,
    meta,
    columns,
    depends_on,
    metadata_filename,
    run_id,
    run_timestamp,
    unique_record_id
)
    select
        unique_id,
        invocation_id,
        original_file_path,
        name,
        resource_type,
        "group",
        description,
        database,
        schema,
        compiled_sql,
        created_at,
        tags,
        sources,
        config,
        meta,
        columns,
        depends_on,
        metadata_filename,
        run_id,
        run_timestamp,
        unique_record_id
    from {{ manifest_nodes_tbl }}_temp
;

commit;

-------------------------------sources-----------------------------------

create or replace temp table {{ manifest_sources_tbl }}_temp like {{ manifest_sources_tbl }};

insert into {{ manifest_sources_tbl }}_temp
 (
    unique_id,
    invocation_id,
    source_name,
    source_description,
    database,
    schema,
    created_at,
    freshness,
    metadata_filename,
    run_id,
    run_timestamp,
    unique_record_id
)
    select
        $1:unique_id::varchar as unique_id,
        $1:invocation_id::varchar as invocation_id,
        $1:source_name::varchar as source_name,
        $1:source_description::varchar as source_description,
        $1:database::varchar as database,
        $1:schema::varchar as schema,
        $1:created_at::varchar as created_at,
        $1:freshness::varchar as freshness,
        metadata$filename as metadata_filename,
        '{{ run_id }}' as run_id,
        current_timestamp as run_timestamp,
        unique_id || '||' || invocation_id as unique_record_id
    from @s3_stage_manifest (pattern => '.*sources.json')
;

begin transaction;

delete from {{ manifest_sources_tbl }}
where unique_record_id in (select unique_record_id from {{ manifest_sources_tbl }}_temp);

insert into {{ manifest_sources_tbl }}
(
    unique_id,
    invocation_id,
    source_name,
    source_description,
    database,
    schema,
    created_at,
    freshness,
    metadata_filename,
    run_id,
    run_timestamp,
    unique_record_id
)
    select
        unique_id,
        invocation_id,
        source_name,
        source_description,
        database,
        schema,
        created_at,
        freshness,
        metadata_filename,
        run_id,
        run_timestamp,
        unique_record_id
    from {{ manifest_sources_tbl }}_temp
;

commit;

-------------------------------docs-----------------------------------

create or replace temp table {{ manifest_docs_tbl }}_temp like {{ manifest_docs_tbl }};

insert into {{ manifest_docs_tbl }}_temp
(
    unique_id,
    invocation_id,
    name,
    resource_type,
    original_file_path,
    block_contents,
    metadata_filename,
    run_id,
    run_timestamp,
    unique_record_id
)
    select
        $1:unique_id::varchar as unique_id,
        $1:invocation_id::varchar as invocation_id,
        $1:name::varchar as name,
        $1:resource_type::varchar as resource_type,
        $1:original_file_path::varchar as original_file_path,
        $1:block_contents::varchar as block_contents,
        metadata$filename as metadata_filename,
        '{{ run_id }}' as run_id,
        current_timestamp as run_timestamp,
        unique_id || '||' || invocation_id as unique_record_id
    from @s3_stage_manifest (pattern => '.*docs.json')
;

begin transaction;

delete from {{ manifest_docs_tbl }}
where unique_record_id in (select unique_record_id from {{ manifest_docs_tbl }}_temp);

insert into {{ manifest_docs_tbl }}
(
    unique_id,
    invocation_id,
    name,
    resource_type,
    original_file_path,
    block_contents,
    metadata_filename,
    run_id,
    run_timestamp,
    unique_record_id
)
    select
        unique_id,
        invocation_id,
        name,
        resource_type,
        original_file_path,
        block_contents,
        metadata_filename,
        run_id,
        run_timestamp,
        unique_record_id
    from {{ manifest_docs_tbl }}_temp
;

commit;

-------------------------------groups-----------------------------------

create or replace temp table {{ manifest_groups_tbl }}_temp like {{ manifest_groups_tbl }};

insert into {{ manifest_groups_tbl }}_temp
(
    group_id,
    invocation_id,
    name,
    resource_type,
    path,
    owner,
    metadata_filename,
    run_id,
    run_timestamp,
    unique_record_id
)
    select
        $1:json_key::varchar as group_id,
        $1:invocation_id::varchar as invocation_id,
        $1:name::varchar as name,
        $1:resource_type::varchar as resource_type,
        $1:path::varchar as path,
        $1:owner::varchar as owner,
        metadata$filename as metadata_filename,
        '{{ run_id }}' as run_id,
        current_timestamp as run_timestamp,
        group_id || '||' || invocation_id as unique_record_id
    from @s3_stage_manifest (pattern => '.*groups.json')
;

begin transaction;

delete from {{ manifest_groups_tbl }}
where unique_record_id in (select unique_record_id from {{ manifest_groups_tbl }}_temp);

insert into {{ manifest_groups_tbl }}
(
    group_id,
    invocation_id,
    name,
    resource_type,
    path,
    owner,
    metadata_filename,
    run_id,
    run_timestamp,
    unique_record_id
)
    select
        group_id,
        invocation_id,
        name,
        resource_type,
        path,
        owner,
        metadata_filename,
        run_id,
        run_timestamp,
        unique_record_id
    from {{ manifest_groups_tbl }}_temp
;

commit;

-------------------------------disabled-----------------------------------

create or replace temp table {{ manifest_disabled_tbl }}_temp like {{ manifest_disabled_tbl }};

insert into {{ manifest_disabled_tbl }}_temp
(
    unique_id,
    invocation_id,
    "group",
    original_file_path,
    name,
    resource_type,
    enabled,
    created_at,
    tags,
    config,
    meta,
    metadata_filename,
    run_id,
    run_timestamp,
    unique_record_id
)
    select
        $1:unique_id::varchar as unique_id,
        $1:invocation_id::varchar as invocation_id,
        $1:group::varchar as "group",
        $1:original_file_path::varchar as original_file_path,
        $1:name::varchar as name,
        $1:resource_type::varchar as resource_type,
        $1:enabled::varchar as enabled,
        $1:created_at::varchar as created_at,
        $1:tags::varchar as tags,
        $1:config::varchar as config,
        $1:meta::varchar as meta,
        metadata$filename as metadata_filename,
        '{{ run_id }}' as run_id,
        current_timestamp as run_timestamp,
        unique_id || '||' || invocation_id as unique_record_id
    from @s3_stage_manifest (pattern => '.*disabled.json')
;

begin transaction;

delete from {{ manifest_disabled_tbl }}
where unique_record_id in (select unique_record_id from {{ manifest_disabled_tbl }}_temp);

insert into {{ manifest_disabled_tbl }}
(
    unique_id,
    invocation_id,
    "group",
    original_file_path,
    name,
    resource_type,
    enabled,
    created_at,
    tags,
    config,
    meta,
    metadata_filename,
    run_id,
    run_timestamp,
    unique_record_id
)
    select
        unique_id,
        invocation_id,
        "group",
        original_file_path,
        name,
        resource_type,
        enabled,
        created_at,
        tags,
        config,
        meta,
        metadata_filename,
        run_id,
        run_timestamp,
        unique_record_id
    from {{ manifest_disabled_tbl }}_temp
;

commit;

-------------------------------parent_map-----------------------------------

create or replace temp table {{ manifest_parent_map_tbl }}_temp like {{ manifest_parent_map_tbl }};

insert into {{ manifest_parent_map_tbl }}_temp
(
    node_id,
    parent_node_id,
    invocation_id,
    metadata_filename,
    run_id,
    run_timestamp,
    unique_record_id
)
    select
        $1:json_key::varchar as node_id,
        $1:value::varchar as parent_node_id,
        $1:invocation_id::varchar as invocation_id,
        metadata$filename as metadata_filename,
        '{{ run_id }}' as run_id,
        current_timestamp as run_timestamp,
        node_id || '||' || parent_node_id || '||' || invocation_id as unique_record_id
    from @s3_stage_manifest (pattern => '.*parent_map.json')
;

begin transaction;

delete from {{ manifest_parent_map_tbl }}
where unique_record_id in (select unique_record_id from {{ manifest_parent_map_tbl }}_temp);

insert into {{ manifest_parent_map_tbl }}
(
    node_id,
    parent_node_id,
    invocation_id,
    metadata_filename,
    run_id,
    run_timestamp,
    unique_record_id
)
    select
        node_id,
        parent_node_id,
        invocation_id,
        metadata_filename,
        run_id,
        run_timestamp,
        unique_record_id
    from {{ manifest_parent_map_tbl }}_temp
;

commit;

-------------------------------child_map-----------------------------------

create or replace temp table {{ manifest_child_map_tbl }}_temp like {{ manifest_child_map_tbl }};

insert into {{ manifest_child_map_tbl }}_temp
(
    node_id,
    child_node_id,
    invocation_id,
    metadata_filename,
    run_id,
    run_timestamp,
    unique_record_id
)
    select
        $1:json_key::varchar as node_id,
        $1:value::varchar as child_node_id,
        $1:invocation_id::varchar as invocation_id,
        metadata$filename as metadata_filename,
        '{{ run_id }}' as run_id,
        current_timestamp as run_timestamp,
        node_id || '||' || child_node_id || '||' || invocation_id as unique_record_id
    from @s3_stage_manifest (pattern => '.*child_map.json')
;

begin transaction;

delete from {{ manifest_child_map_tbl }}
where unique_record_id in (select unique_record_id from {{ manifest_child_map_tbl }}_temp);

insert into {{ manifest_child_map_tbl }}
(
    node_id,
    child_node_id,
    invocation_id,
    metadata_filename,
    run_id,
    run_timestamp,
    unique_record_id
)
    select
        node_id,
        child_node_id,
        invocation_id,
        metadata_filename,
        run_id,
        run_timestamp,
        unique_record_id
    from {{ manifest_child_map_tbl }}_temp
;

commit;

-------------------------------groups_map-----------------------------------

create or replace temp table {{ manifest_group_map_tbl }}_temp like {{ manifest_group_map_tbl }};

insert into {{ manifest_group_map_tbl }}_temp
(
    group_id,
    node_id,
    invocation_id,
    metadata_filename,
    run_id,
    run_timestamp,
    unique_record_id
)
    select
        $1:json_key::varchar as group_id,
        $1:value::varchar as node_id,
        $1:invocation_id::varchar as invocation_id,
        metadata$filename as metadata_filename,
        '{{ run_id }}' as run_id,
        current_timestamp as run_timestamp,
        node_id || '||' || invocation_id as unique_record_id
    from @s3_stage_manifest (pattern => '.*group_map.json')
;

begin transaction;

delete from {{ manifest_group_map_tbl }}
where unique_record_id in (select unique_record_id from {{ manifest_group_map_tbl }}_temp);

insert into {{ manifest_group_map_tbl }}
(
    node_id,
    group_id,
    invocation_id,
    metadata_filename,
    run_id,
    run_timestamp,
    unique_record_id
)
    select
        node_id,
        group_id,
        invocation_id,
        metadata_filename,
        run_id,
        run_timestamp,
        unique_record_id
    from {{ manifest_group_map_tbl }}_temp
;

commit;
