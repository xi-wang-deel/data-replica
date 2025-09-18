-- stg_deel_mobility__immigration_document_requirements.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_mobility',
    unique_key = '',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as immigration_document_requirement_id,
        country_requirement_process_id,
        s3_file_id,

        -- Strings
        description,
        requirement_type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_mobility_stream', 'immigration_document_requirements') }}
    where
        "_meta/op" != 'd'
)

select *
from final
