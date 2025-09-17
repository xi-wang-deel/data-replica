-- stg_deel_employment__payroll_report_item_templates.sql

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
        id as payroll_report_item_template_id,
        payroll_legal_entity_id,

        -- Strings
        name as template_name,
        number_separator,
        header_position,
        employee_number_column_name,

        -- Numerics
        header_rows,

        -- Booleans
        "_meta/op" = 'd' as is_templated_deleted,

        -- Dates

        -- Timestamps
        created_at as template_created_at,
        updated_at as template_updated_at,

        iff("_meta/op" = 'd', _record_merged_at::timestamp_ntz, null) as template_deleted_at

        -- Semi-structured data

    from {{ source('deel_employment_stream', 'payroll_report_item_templates') }}
    where name != 'Test'
)

select *
from final
