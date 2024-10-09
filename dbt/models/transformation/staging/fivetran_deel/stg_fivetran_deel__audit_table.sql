-- stg_fivetran_deel__audit_table.sql

{{
  config(
    materialized = 'view',
    schema = 'fivetran_deel',
    tags = ['fivetran']
  )
}}

with final as (
    select
        -- IDs
        -- couldn't find unique key
        unique_table_sync_key,
        destination_id,
        connector_id,

        -- Strings
        connector_name,
        schema_name,
        table_name,
        destination_name,

        -- Numerics
        sum_rows_replaced_or_inserted,
        sum_rows_updated,
        sum_rows_deleted,

        -- Booleans

        -- Dates
        sync_start_day::date as sync_start_date,

        -- Timestamp
        sync_start,
        sync_end,
        write_to_table_start,
        write_to_table_end

    from {{ source('fivetran_log_fivetran_platform', 'fivetran_platform__audit_table') }}
)

select *
from final
