-- stg_deel_mobility__document_files.sql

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
        id as file_id,
        document_id,
        s3_file_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_mobility', 'document_files') }}
    where
        _fivetran_deleted = false
)

select *
from final
