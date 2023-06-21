-- stg_deel_public__spreadsheet_import_jobs.sql.sql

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
        id,
        spreadsheet_import_job_id,
        process_result['contractId']::string as contract_id,
        process_result['contractOid']::string as contract_oid,

        -- Strings
        status,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,

        -- Semi-structured data
        data,
        metadata,
        process_result,
        errors

    from {{ source('deel_public', 'spreadsheet_import_rows') }}
    where _fivetran_deleted = false
)

select *
from final
