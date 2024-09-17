-- stg_deel_form_builder__form_revisions.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_form_builder',
    unique_key = 'form_revision_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as form_revision_id,
        form_id,


        -- Strings
        version,
        status,
        title,
        subtitle,


        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        created_at,
        updated_at,
        _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_form_builder', 'form_revisions') }}
    where
        _fivetran_deleted = false
)

select *
from final
