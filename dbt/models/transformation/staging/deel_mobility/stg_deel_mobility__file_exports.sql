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
        parse_json(submission_ids) as submission_ids,

        -- Strings
        name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        deleted_at::timestamp_tz as deleted_at,
        _record_merged_at::timestamp_tz as _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_mobility_stream', 'file_exports') }}
    where
        "_meta/op" != 'd'
        and
        deleted_at is null
)

select *
from final
