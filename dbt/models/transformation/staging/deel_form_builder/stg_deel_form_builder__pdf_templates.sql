-- stg_deel_form_builder__pdf_templates.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_form_builder',
    unique_key = 'pdf_template_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as pdf_template_id,
        creator_profile_public_id,

        -- Strings
        name,
        template,
        type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        created_at,
        updated_at,
        _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_form_builder', 'pdf_templates') }}
    where
        _fivetran_deleted = false
)

select *
from final
