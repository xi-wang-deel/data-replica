-- stg_deel_payroll_processing_api__vendor_mapping_history

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_processing_api',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as vendor_mapping_history_id,

        -- Strings
        operation,
        vendor,

        -- Numerics
        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_ntz as created_at,

        -- Semi-structured data
        history

    from {{ source('deel_payroll_processing_api', 'vendor_mapping_history') }}
    where _fivetran_deleted = false
)

select *
from final
