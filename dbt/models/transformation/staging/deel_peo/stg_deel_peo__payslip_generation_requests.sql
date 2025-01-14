--stg_deel_peo__payslip_generation_requests.sql

{{ config(
    materialized = 'view',
    schema = 'deel_peo',
    tags = ['hourly'],
) }}

with final as (
    select
        -- IDs
        id as payslip_generation_request_id,
        peo_contract_id,
        payroll_event_id,
        payroll_package_id,
        voucher_id,

        -- Strings
        status,
        reason,
        deel_file,

        -- Numerics
        retry_count,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_peo', 'payslip_generation_requests') }}
    where _fivetran_deleted = false
)

select *
from final
