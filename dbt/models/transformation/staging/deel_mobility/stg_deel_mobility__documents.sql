-- stg_deel_mobility__documents.sql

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
        id as document_id,
        owner_id,
        immigration_document_requirement_id,
        document_type_id,
        author_id,

        -- Strings

        -- Numerics

        -- Booleans
        in_immigration_wallet as is_in_immigration_wallet,

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_mobility_stream', 'documents') }}
    where
        "_meta/op" != 'd'
)

select *
from final
