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
        history['homeId']::string as home_id,
        history['vendorId']::string as vendor_id,

        -- Strings
        operation,
        coalesce(history['vendor']::string, vendor) as vendor,
        history['homeTable']::string as home_table,
        history['vendorEntity']::string as vendor_entity,

        -- Numerics
        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_ntz as created_at,

        -- Semi-structured data
        history

    from {{ source('deel_payroll_processing_api_stream', 'vendor_mapping_history') }}
    where "_meta/op" != 'd'
)

select *
from final
