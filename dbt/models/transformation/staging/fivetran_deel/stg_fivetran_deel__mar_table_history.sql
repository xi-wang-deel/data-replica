-- stg_fivetran_deel__mar_table_history.sql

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
        {{ dbt_utils.generate_surrogate_key(['destination_id', 'connection_id', 'schema_name', 'table_name', 'measured_month']) }} as unique_key,
        destination_id,
        -- added an alias to keep backwards compatibility
        connection_id as connector_id,
        -- same as connector_id for new models usage
        connection_id,

        -- Strings
        -- added an alias to keep backwards compatibility
        connection_name as connector_name,
        -- same as connector_id for new models usage
        connection_name,
        schema_name,
        table_name,
        connector_type,
        destination_name,

        -- Numerics
        free_monthly_active_rows as active_rows_free_monthly,
        paid_monthly_active_rows as active_rows_paid_monthly,
        total_monthly_active_rows as active_rows_total_monthly,

        -- Booleans

        -- Dates
        measured_month as date_month

        -- Timestamps

        -- Semi-structured data

    from {{ source('fivetran_log_fivetran_platform', 'fivetran_platform__mar_table_history') }}
)

select *
from final
