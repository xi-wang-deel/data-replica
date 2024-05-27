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
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_mobility', 'documents') }}
    where
        _fivetran_deleted = false
)

select *
from final
