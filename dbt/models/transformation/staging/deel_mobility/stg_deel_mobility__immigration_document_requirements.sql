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
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_mobility', 'immigration_document_requirements') }}
    where
        _fivetran_deleted = false
)

select *
from final
