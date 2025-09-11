-- stg_deel_payroll_processing_api__tax_vendor_code_mapping.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_processing_api',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id::string as tax_vendor_code_mapping_id,
        tax_id::string as tax_id,
        updated_by::string as updated_by_user_id,

        -- Strings
        vendor_tax_code,
        vendor::string as vendor,

        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        asserted_from::timestamp_ntz as effective_from,
        asserted_to::timestamp_ntz as effective_to,
        created_at::timestamp_ntz as created_at,

        -- Semi-structured data
        parse_json(vendorExtra::varchar) as vendor_extra --noqa

    from {{ source('deel_payroll_processing_api_stream', 'tax_vendor_code_mapping') }}
    where "_meta/op" != 'd'
)

select *
from final
