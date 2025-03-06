-- stg_security_monitoring__admin_account_usage_query_history_archive

{{
  config(
    materialized = 'view',
    schema = 'security_monitoring',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        schema_id,
        session_id,
        run_id,
        query_id,
        transaction_id,
        warehouse_id,
        database_id,

        -- Strings
        rows_unloaded,
        external_function_total_sent_rows,
        partitions_total,
        rows_deleted,
        query_parameterized_hash,
        external_function_total_received_rows,
        partitions_scanned,
        release_version,
        execution_time,
        execution_status,
        bytes_written_to_result,
        outbound_data_transfer_region,
        inbound_data_transfer_region,
        transaction_blocked_time,
        query_parameterized_hash_version,
        total_elapsed_time,
        query_acceleration_bytes_scanned,
        error_code,
        query_hash,
        query_acceleration_partitions_scanned,
        bytes_read_from_result,
        bytes_written,
        warehouse_size,
        role_name,
        rows_produced,
        warehouse_name,
        query_tag,
        schema_name,
        compilation_time,
        rows_inserted,
        credits_used_cloud_services,
        rows_updated,
        child_queries_wait_time,
        query_load_percent,
        error_message,
        inbound_data_transfer_bytes,
        query_type,
        query_acceleration_upper_limit_scale_factor,
        database_name,
        query_hash_version,
        bytes_spilled_to_remote_storage,
        bytes_scanned,
        bytes_sent_over_the_network,
        external_function_total_sent_bytes,
        inbound_data_transfer_cloud,
        queued_repair_time,
        is_client_generated_statement,
        queued_overload_time,
        outbound_data_transfer_bytes,
        user_name,
        external_function_total_invocations,
        query_text,
        role_type,
        bytes_deleted,
        outbound_data_transfer_cloud,
        cluster_number,
        warehouse_type,
        bytes_spilled_to_local_storage,
        queued_provisioning_time,
        percentage_scanned_from_cache,
        external_function_total_received_bytes,
        list_external_files_time,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        run_timestamp,
        start_time,
        end_time

    from {{ source('security_monitoring', 'admin_account_usage_query_history_archive') }}
)

select *
from final
