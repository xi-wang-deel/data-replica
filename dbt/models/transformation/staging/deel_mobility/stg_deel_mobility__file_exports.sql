-- stg_deel_mobility__file_exports.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_mobility',
    unique_key = 'file_export_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as file_export_id,
        external_pdf_template_id,
        process_id,
        document_id,
        submission_ids,

        -- Strings
        name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        created_at,
        updated_at,
        deleted_at,
        _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_mobility', 'file_exports') }}
    where
        _fivetran_deleted = false
        and
        deleted_at is null
)

select *
from final
