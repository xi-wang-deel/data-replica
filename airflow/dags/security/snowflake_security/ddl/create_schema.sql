{% from 'vars.jinja' import warehouse_, roles_table, users_table, grants_table, warehouse_table,query_history_table, roles_view, roles_active_view, users_view, users_active_view,  grants_view, warehouse_view, warehouse_active_view, query_history_view, access_history_table, access_history_view, account_usage_query_history_table, account_usage_query_history_view with context %}

{% set warehouse_ = warehouse_ | default("placeholder") %}
{% set roles_table = roles_table | default("placeholder") %}
{% set users_table = users_table | default("placeholder") %}
{% set grants_table = grants_table | default("placeholder") %}
{% set query_history_table = query_history_table | default("placeholder") %}
{% set access_history_table = access_history_table | default("placeholder") %}
{% set account_usage_query_history_table = account_usage_query_history_table | default("placeholder") %}
{% set warehouse_table = warehouse_table | default("placeholder") %}
{% set roles_view = roles_view | default("placeholder") %}
{% set roles_active_view = roles_active_view | default("placeholder") %}
{% set users_view = users_view | default("placeholder") %}
{% set users_active_view = users_active_view | default("placeholder") %}
{% set grants_view = grants_view | default("placeholder") %}
{% set warehouse_view = warehouse_view | default("placeholder") %}
{% set warehouse_active_view = warehouse_active_view | default("placeholder") %}
{% set query_history_view = query_history_view | default("placeholder") %}
{% set access_history_view = access_history_view | default("placeholder") %}
{% set account_usage_query_history_view = account_usage_query_history_view | default("placeholder") %}

use role monitoring;
use warehouse {{ warehouse_ }};


create table if not exists {{ roles_table }}
(
    created_on timestamp,
    name varchar,
    is_default varchar,
    is_current varchar,
    is_inherited varchar,
    assigned_to_users varchar,
    granted_to_roles varchar,
    granted_roles varchar,
    owner varchar,
    comment varchar,
    run_id varchar,
    run_timestamp timestamp_ltz
)
cluster by (name, run_timestamp::date)
;

create or replace view {{ roles_view }} as
select
    created_on,
    name,
    is_default,
    is_current,
    is_inherited,
    assigned_to_users,
    granted_to_roles,
    granted_roles,
    owner,
    comment,
    run_id,
    run_timestamp
from {{ roles_table }}
qualify row_number() over (partition by name order by run_timestamp desc) = 1;

create or replace view {{ roles_active_view }} as
select
    created_on,
    name,
    is_default,
    is_current,
    is_inherited,
    assigned_to_users,
    granted_to_roles,
    granted_roles,
    owner,
    comment,
    run_id,
    run_timestamp
from {{ roles_table }}
where run_timestamp = (select max(run_timestamp) from {{ roles_table }});

create table if not exists {{ users_table }}
(
    name varchar,
    created_on timestamp,
    login_name varchar,
    display_name varchar,
    first_name varchar,
    last_name varchar,
    email varchar,
    mins_to_unlock varchar,
    days_to_expiry varchar,
    comment varchar,
    disabled varchar,
    must_change_password varchar,
    snowflake_lock varchar,
    default_warehouse varchar,
    default_namespace varchar,
    default_role varchar,
    default_secondary_roles varchar,
    ext_authn_duo varchar,
    ext_authn_uid varchar,
    mins_to_bypass_mfa varchar,
    owner varchar,
    last_success_login varchar,
    expires_at_time varchar,
    locked_until_time varchar,
    has_password varchar,
    has_rsa_public_key varchar,
    run_id varchar,
    run_timestamp timestamp_ltz
)
cluster by (login_name, run_timestamp::date)
;

create or replace view {{ users_view }} as
select
    name,
    created_on,
    login_name,
    display_name,
    first_name,
    last_name,
    email,
    mins_to_unlock,
    days_to_expiry,
    comment,
    disabled,
    must_change_password,
    snowflake_lock,
    default_warehouse,
    default_namespace,
    default_role,
    default_secondary_roles,
    ext_authn_duo,
    ext_authn_uid,
    mins_to_bypass_mfa,
    owner,
    last_success_login,
    expires_at_time,
    locked_until_time,
    has_password,
    has_rsa_public_key,
    run_id,
    run_timestamp
from {{ users_table }}
qualify row_number() over (partition by login_name order by run_timestamp desc) = 1;

create or replace view {{ users_active_view }} as
select
    name,
    created_on,
    login_name,
    display_name,
    first_name,
    last_name,
    email,
    mins_to_unlock,
    days_to_expiry,
    comment,
    disabled,
    must_change_password,
    snowflake_lock,
    default_warehouse,
    default_namespace,
    default_role,
    default_secondary_roles,
    ext_authn_duo,
    ext_authn_uid,
    mins_to_bypass_mfa,
    owner,
    last_success_login,
    expires_at_time,
    locked_until_time,
    has_password,
    has_rsa_public_key,
    run_id,
    run_timestamp
from {{ users_table }}
where run_timestamp = (select max(run_timestamp) from {{ users_table }});

create table if not exists {{ grants_table }}
(
    created_on timestamp,
    privilege varchar,
    role varchar,
    granted_on varchar,
    name varchar,
    granted_to varchar,
    grantee_name varchar,
    grant_option varchar,
    granted_by varchar,
    granted_by_role_type varchar,
    type varchar,
    run_id varchar,
    run_timestamp timestamp_ltz
)
cluster by (type, name, role, run_timestamp::date)
;

create or replace view {{ grants_view }} as
select
    created_on,
    privilege,
    role,
    granted_on,
    name,
    granted_to,
    grantee_name,
    grant_option,
    granted_by,
    granted_by_role_type,
    type,
    run_id,
    run_timestamp
from {{ grants_table }}
qualify row_number() over (partition by name, type, role order by run_timestamp desc) = 1;

create table if not exists {{ warehouse_table }}
(
    name varchar,
    state varchar,
    type varchar,
    size varchar,
    min_cluster_count varchar,
    max_cluster_count varchar,
    started_clusters varchar,
    running varchar,
    queued varchar,
    is_default varchar,
    is_current varchar,
    auto_suspend varchar,
    auto_resume varchar,
    available varchar,
    provisioning varchar,
    quiescing varchar,
    other varchar,
    created_on varchar,
    resumed_on varchar,
    updated_on varchar,
    owner varchar,
    comment varchar,
    enable_query_acceleration varchar,
    query_acceleration_max_scale_factor varchar,
    resource_monitor varchar,
    actives varchar,
    pendings varchar,
    failed varchar,
    suspended varchar,
    uuid varchar,
    scaling_policy varchar,
    run_id varchar,
    run_timestamp timestamp_ltz
);

create or replace view {{ warehouse_view }} as
select
    name,
    state,
    type,
    size,
    min_cluster_count,
    max_cluster_count,
    started_clusters,
    running,
    queued,
    is_default,
    is_current,
    auto_suspend,
    auto_resume,
    available,
    provisioning,
    quiescing,
    other,
    created_on,
    resumed_on,
    updated_on,
    owner,
    comment,
    enable_query_acceleration,
    query_acceleration_max_scale_factor,
    resource_monitor,
    actives,
    pendings,
    failed,
    suspended,
    uuid,
    scaling_policy,
    run_id,
    run_timestamp
from {{ warehouse_table }}
qualify row_number() over (partition by name order by run_timestamp desc) = 1;

create or replace view {{ warehouse_active_view }} as
select
    name,
    state,
    type,
    size,
    min_cluster_count,
    max_cluster_count,
    started_clusters,
    running,
    queued,
    is_default,
    is_current,
    auto_suspend,
    auto_resume,
    available,
    provisioning,
    quiescing,
    other,
    created_on,
    resumed_on,
    updated_on,
    owner,
    comment,
    enable_query_acceleration,
    query_acceleration_max_scale_factor,
    resource_monitor,
    actives,
    pendings,
    failed,
    suspended,
    uuid,
    scaling_policy,
    run_id,
    run_timestamp
from {{ warehouse_table }}
where run_timestamp = (select max(run_timestamp) from {{ warehouse_table }});

create table if not exists {{ query_history_table }}
(
    query_id varchar,
    query_text varchar,
    database_name varchar,
    schema_name varchar,
    query_type varchar,
    session_id varchar,
    user_name varchar,
    role_name varchar,
    warehouse_name varchar,
    warehouse_size varchar,
    warehouse_type varchar,
    cluster_number varchar,
    query_tag varchar,
    execution_status varchar,
    error_code varchar,
    error_message varchar,
    start_time varchar,
    end_time varchar,
    total_elapsed_time varchar,
    bytes_scanned varchar,
    rows_produced varchar,
    compilation_time varchar,
    execution_time varchar,
    queued_provisioning_time varchar,
    queued_repair_time varchar,
    queued_overload_time varchar,
    transaction_blocked_time varchar,
    outbound_data_transfer_cloud varchar,
    outbound_data_transfer_region varchar,
    outbound_data_transfer_bytes varchar,
    inbound_data_transfer_cloud varchar,
    inbound_data_transfer_region varchar,
    inbound_data_transfer_bytes varchar,
    credits_used_cloud_services varchar,
    list_external_file_time varchar,
    release_version varchar,
    external_function_total_invocations varchar,
    external_function_total_sent_rows varchar,
    external_function_total_received_rows varchar,
    external_function_total_sent_bytes varchar,
    external_function_total_received_bytes varchar,
    is_client_generated_statement varchar,
    run_id varchar,
    run_timestamp timestamp_ltz
);

create or replace view {{ query_history_view }} as
select
    query_id,
    query_text,
    database_name,
    schema_name,
    query_type,
    session_id,
    user_name,
    role_name,
    warehouse_name,
    warehouse_size,
    warehouse_type,
    cluster_number,
    query_tag,
    execution_status,
    error_code,
    error_message,
    start_time,
    end_time,
    total_elapsed_time,
    bytes_scanned,
    rows_produced,
    compilation_time,
    execution_time,
    queued_provisioning_time,
    queued_repair_time,
    queued_overload_time,
    transaction_blocked_time,
    outbound_data_transfer_cloud,
    outbound_data_transfer_region,
    outbound_data_transfer_bytes,
    inbound_data_transfer_cloud,
    inbound_data_transfer_region,
    inbound_data_transfer_bytes,
    credits_used_cloud_services,
    list_external_file_time,
    release_version,
    external_function_total_invocations,
    external_function_total_sent_rows,
    external_function_total_received_rows,
    external_function_total_sent_bytes,
    external_function_total_received_bytes,
    is_client_generated_statement,
    run_id,
    run_timestamp
from {{ query_history_table }}
qualify row_number() over (partition by query_id order by run_timestamp desc) = 1;

create table if not exists {{ access_history_table }}
(
    query_id varchar,
    query_start_time timestamp,
    user_name varchar,
    direct_objects_accessed variant,
    base_objects_accessed variant,
    objects_modified variant,
    object_modified_by_ddl variant,
    policies_referenced variant,
    run_id varchar,
    run_timestamp timestamp_ltz
)
cluster by (query_start_time::date, run_timestamp::date, query_id)
;

create or replace view {{ access_history_view }} as
select
    query_id,
    query_start_time,
    user_name,
    direct_objects_accessed,
    base_objects_accessed,
    objects_modified,
    object_modified_by_ddl,
    policies_referenced,
    run_id,
    run_timestamp
from {{ access_history_table }}
;


create table if not exists {{ account_usage_query_history_table }}
(
    query_id varchar,
    query_text varchar,
    database_id varchar,
    database_name varchar,
    schema_id varchar,
    schema_name varchar,
    query_type varchar,
    session_id varchar,
    user_name varchar,
    role_name varchar,
    warehouse_id varchar,
    warehouse_name varchar,
    warehouse_size varchar,
    warehouse_type varchar,
    cluster_number varchar,
    query_tag varchar,
    execution_status varchar,
    error_code varchar,
    error_message varchar,
    start_time timestamp_ltz,
    end_time timestamp_ltz,
    total_elapsed_time varchar,
    bytes_scanned varchar,
    percentage_scanned_from_cache varchar,
    bytes_written varchar,
    bytes_written_to_result varchar,
    bytes_read_from_result varchar,
    rows_produced varchar,
    rows_inserted varchar,
    rows_updated varchar,
    rows_deleted varchar,
    rows_unloaded varchar,
    bytes_deleted varchar,
    partitions_scanned varchar,
    partitions_total varchar,
    bytes_spilled_to_local_storage varchar,
    bytes_spilled_to_remote_storage varchar,
    bytes_sent_over_the_network varchar,
    compilation_time varchar,
    execution_time varchar,
    queued_provisioning_time varchar,
    queued_repair_time varchar,
    queued_overload_time varchar,
    transaction_blocked_time varchar,
    outbound_data_transfer_cloud varchar,
    outbound_data_transfer_region varchar,
    outbound_data_transfer_bytes varchar,
    inbound_data_transfer_cloud varchar,
    inbound_data_transfer_region varchar,
    inbound_data_transfer_bytes varchar,
    list_external_files_time varchar,
    credits_used_cloud_services varchar,
    release_version varchar,
    external_function_total_invocations varchar,
    external_function_total_sent_rows varchar,
    external_function_total_received_rows varchar,
    external_function_total_sent_bytes varchar,
    external_function_total_received_bytes varchar,
    query_load_percent varchar,
    is_client_generated_statement varchar,
    query_acceleration_bytes_scanned varchar,
    query_acceleration_partitions_scanned varchar,
    query_acceleration_upper_limit_scale_factor varchar,
    transaction_id varchar,
    child_queries_wait_time varchar,
    role_type varchar,
    query_hash varchar,
    query_hash_version varchar,
    query_parameterized_hash varchar,
    query_parameterized_hash_version varchar,
    run_id varchar,
    run_timestamp timestamp_ltz
) cluster by (start_time::date, database_name, query_type, user_name);

create or replace view {{ account_usage_query_history_view }} as
select
    query_id,
    query_text,
    database_id,
    database_name,
    schema_id,
    schema_name,
    query_type,
    session_id,
    user_name,
    role_name,
    warehouse_id,
    warehouse_name,
    warehouse_size,
    warehouse_type,
    cluster_number,
    query_tag,
    execution_status,
    error_code,
    error_message,
    start_time,
    end_time,
    total_elapsed_time,
    bytes_scanned,
    percentage_scanned_from_cache,
    bytes_written,
    bytes_written_to_result,
    bytes_read_from_result,
    rows_produced,
    rows_inserted,
    rows_updated,
    rows_deleted,
    rows_unloaded,
    bytes_deleted,
    partitions_scanned,
    partitions_total,
    bytes_spilled_to_local_storage,
    bytes_spilled_to_remote_storage,
    bytes_sent_over_the_network,
    compilation_time,
    execution_time,
    queued_provisioning_time,
    queued_repair_time,
    queued_overload_time,
    transaction_blocked_time,
    outbound_data_transfer_cloud,
    outbound_data_transfer_region,
    outbound_data_transfer_bytes,
    inbound_data_transfer_cloud,
    inbound_data_transfer_region,
    inbound_data_transfer_bytes,
    list_external_files_time,
    credits_used_cloud_services,
    release_version,
    external_function_total_invocations,
    external_function_total_sent_rows,
    external_function_total_received_rows,
    external_function_total_sent_bytes,
    external_function_total_received_bytes,
    query_load_percent,
    is_client_generated_statement,
    query_acceleration_bytes_scanned,
    query_acceleration_partitions_scanned,
    query_acceleration_upper_limit_scale_factor,
    transaction_id,
    child_queries_wait_time,
    role_type,
    query_hash,
    query_hash_version,
    query_parameterized_hash,
    query_parameterized_hash_version,
    run_id,
    run_timestamp
from {{ account_usage_query_history_table }};