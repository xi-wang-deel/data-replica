-- stg_deel_payroll_control_center__payslip_status_tracking.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_control_center',
    tags = ['hourly']
) }}


with final as (
    select
        -- IDs
        id as pcc_payslip_status_tracking_id,
        payroll_tracking_cycle_id,
        payroll_package_id,
        payslip_id,

        -- Strings
        status,

        -- Numerics
        package_version,

        -- Booleans
        -- Dates
        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_payroll_control_center', 'payslip_status_tracking') }}
    where _fivetran_deleted = false
)

select *
from final
