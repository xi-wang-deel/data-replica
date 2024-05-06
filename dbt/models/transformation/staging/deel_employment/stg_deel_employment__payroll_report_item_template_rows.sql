-- stg_deel_employment__payroll_report_item_template_rows.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as payroll_report_item_template_row_id,
        payroll_report_column_id,
        payroll_report_item_template_id,

        -- Strings
        column_name,

        -- Numerics

        -- Booleans
        should_not_map,
        _fivetran_deleted as is_template_row_deleted,

        -- Dates

        -- Timestamps
        created_at as template_row_created_at,
        updated_at as template_row_updated_at,
        _fivetran_synced::timestamp_ntz as record_synced_at

        -- Semi-structured data

    from {{ source('deel_employment', 'payroll_report_item_template_rows') }}
)

select *
from final
