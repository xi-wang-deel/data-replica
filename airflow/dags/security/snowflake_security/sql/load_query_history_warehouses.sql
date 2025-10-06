{% from 'vars.jinja' import warehouse_, query_history_table, query_history_view, run_id with context %}
{% set warehouse_ = warehouse_ | default("placeholder") %}
{% set query_history_table = query_history_table | default("placeholder") %}
{% set query_history_view = query_history_view | default("placeholder") %}
{% set run_id = run_id | default("placeholder") %}

{% set _type = ti.task_id.split(".")[0] | default("placeholder") %}
{% set name_list = ti.xcom_pull(task_ids=_type ~ ".ingest_" ~ _type) | default("placeholder") %}

use role monitoring;
use warehouse {{ warehouse_ }};

{% for item in name_list %}

    insert into {{ query_history_table }}
    (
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
    )
    select
        a.query_id,
        a.query_text,
        a.database_name,
        a.schema_name,
        a.query_type,
        a.session_id,
        a.user_name,
        a.role_name,
        a.warehouse_name,
        a.warehouse_size,
        a.warehouse_type,
        a.cluster_number,
        a.query_tag,
        a.execution_status,
        a.error_code,
        a.error_message,
        a.start_time,
        a.end_time,
        a.total_elapsed_time,
        a.bytes_scanned,
        a.rows_produced,
        a.compilation_time,
        a.execution_time,
        a.queued_provisioning_time,
        a.queued_repair_time,
        a.queued_overload_time,
        a.transaction_blocked_time,
        a.outbound_data_transfer_cloud,
        a.outbound_data_transfer_region,
        a.outbound_data_transfer_bytes,
        a.inbound_data_transfer_cloud,
        a.inbound_data_transfer_region,
        a.inbound_data_transfer_bytes,
        a.credits_used_cloud_services,
        a.list_external_file_time,
        a.release_version,
        a.external_function_total_invocations,
        a.external_function_total_sent_rows,
        a.external_function_total_received_rows,
        a.external_function_total_sent_bytes,
        a.external_function_total_received_bytes,
        a.is_client_generated_statement,
        '{{ run_id }}' as run_id,
        current_timestamp
    from
        table(snowflake.information_schema.query_history_by_warehouse(
            warehouse_name => '{{ item["name"] }}', to_timestamp_ltz(current_date - 1), to_timestamp_ltz(current_date), RESULT_LIMIT => 10000
        )) as a
    left join {{ query_history_view }} as b on b.query_id = a.query_id and b.start_time > dateadd(day, -1, to_timestamp_ltz(current_date - 1))
    where b.query_id is null;
{% endfor %}
