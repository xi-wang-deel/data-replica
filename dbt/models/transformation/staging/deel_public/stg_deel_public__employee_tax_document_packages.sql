-- stg_deel_public__employee_tax_document_packages.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly','test-tag']
  )
}}

with final as (
    select
        -- IDs
        id as employee_tax_document_package_id,
        client_legal_entity_id,
        uploader_id,

        -- Strings
        upload_status,
        file,
        document_type,
        country,
        experience_type,

        -- Numerics
        year,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_public_stream', 'employee_tax_document_packages') }}
    where "_meta/op" != 'd'
)

select *
from final
