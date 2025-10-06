-- stg_deel_payroll_processing_api__payslip_item_templates.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_processing_api',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as payslip_item_template_id,
        public_id,

        -- Strings
        name,
        item_category,
        item_type,
        input_category,
        input_sub_category,
        input_unit_of_measure,

        -- Numerics
        -- Booleans
        is_employee_item,
        is_active,
        input_add_to_employer_cost as is_added_to_employer_cost,
        input_included_in_g2n_report as is_included_in_g2n_report,
        input_appears_on_g2n as is_on_g2n,
        input_can_be_recurring as is_recurring,
        input_client_enabled as is_client_enabled,
        input_deel_enabled as is_deel_enabled,
        input_is_adjustable as is_adjustable,
        input_supported_in_payroll_report as is_supported_in_payroll_report,

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_payroll_processing_api_stream', 'payslip_item_templates') }}
    where "_meta/op" != 'd'
)

select *
from final
