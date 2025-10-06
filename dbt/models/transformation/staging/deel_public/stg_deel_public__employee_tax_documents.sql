-- stg_deel_public__employee_tax_documents.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as employee_tax_document_id,
        eor_contract_id,
        tax_document_package_id,
        rejected_by_id,
        uploader_id,
        gp_contract_id,
        hris_contract_id,
        peo_contract_id,
        contract_oid,

        -- Strings
        status,
        file,

        -- Numerics
        published_by,

        -- Booleans

        -- Dates

        -- Timestamps
        published_at::timestamp_tz as published_at,
        rejected_at::timestamp_tz as rejected_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_public_stream', 'employee_tax_documents') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
        and {{ filter_out_test_contract_oid('contract_oid') }}
)

select *
from final
