-- stg_fivetran_deel__mar_table_history.sql

{{
  config(
    materialized = 'view',
    schema = 'fivetran_deel',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['destination_id', 'connector_id', 'schema_name', 'table_name', 'measured_month']) }} as unique_key,
        destination_id,
        connector_id,

        -- Strings
        connector_name,
        schema_name,
        table_name,
        connector_type,
        destination_name,

        -- Numerics
        free_monthly_active_rows,
        paid_monthly_active_rows,
        total_monthly_active_rows,

        -- Booleans

        -- Dates
        measured_month,

        -- timestamps
        last_measured_at
        -- Semi-structured data

    from {{ source('fivetran_log_fivetran_platform', 'fivetran_platform__mar_table_history') }}
)

select *
from final
