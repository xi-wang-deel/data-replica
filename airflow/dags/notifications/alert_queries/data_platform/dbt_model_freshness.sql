select
    connector_name as connector_name,
    schema_name as schema_name,
    table_name::varchar as table_name,
    max(write_to_table_end) as last_write_at,
    abs(timestampdiff(hour, current_timestamp, max(write_to_table_end))) as hours_since_last_sync
from raw.fivetran_log_fivetran_platform.fivetran_platform__audit_table
group by all
having hours_since_last_sync > 3
order by 5 desc
