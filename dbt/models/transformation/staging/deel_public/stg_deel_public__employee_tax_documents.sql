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
        published_by,

        -- Strings
        status,
        file,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        published_at,
        rejected_at,
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_public', 'employee_tax_documents') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
        and {{ filter_out_test_contract_id('eor_contract_id') }}
        and {{ filter_out_test_contract_id('gp_contract_id') }}
        and {{ filter_out_test_contract_id('hris_contract_id') }}
        and {{ filter_out_test_contract_id('peo_contract_id') }}
)

select *
from final
