-- stg_security_monitoring__query_history_archive

{{
  config(
    materialized = 'incremental',
    transient = false,
    schema = 'security_monitoring',
    tags = ['daily'],
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        run_id,
        query_id,
        session_id,

        -- Strings
        error_code,
        execution_time,
        external_function_total_received_bytes,
        is_client_generated_statement,
        outbound_data_transfer_region,
        schema_name,
        compilation_time,
        queued_repair_time,
        inbound_data_transfer_region,
        external_function_total_received_rows,
        role_name,
        warehouse_size,
        user_name,
        bytes_scanned,
        inbound_data_transfer_cloud,
        queued_provisioning_time,
        error_message,
        start_time,
        query_text,
        external_function_total_invocations,
        query_tag,
        release_version,
        external_function_total_sent_rows,
        inbound_data_transfer_bytes,
        transaction_blocked_time,
        cluster_number,
        query_type,
        warehouse_name,
        execution_status,
        list_external_file_time,
        outbound_data_transfer_bytes,
        total_elapsed_time,
        outbound_data_transfer_cloud,
        credits_used_cloud_services,
        rows_produced,
        queued_overload_time,
        external_function_total_sent_bytes,
        end_time,
        warehouse_type,
        database_name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        run_timestamp

    from {{ source('security_monitoring', 'query_history_archive') }}
    {% if is_incremental() %} --noqa
        where start_time > (select max(start_time) from {{ this }})
    {% endif %}
)

select *
from final
