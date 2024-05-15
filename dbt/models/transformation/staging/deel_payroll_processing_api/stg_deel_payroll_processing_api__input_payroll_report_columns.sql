-- stg_deel_payroll_processing_api__input_payroll_report_columns.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_processing_api',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as input_payroll_report_column_id,
        payroll_report_column_id,
        payslip_item_template_id,
        legal_entity_id,

        -- Strings
        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_payroll_processing_api', 'input_payroll_report_columns') }}
    where _fivetran_deleted = false
)

select *
from final
