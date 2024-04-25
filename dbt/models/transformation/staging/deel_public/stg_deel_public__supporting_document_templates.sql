-- stg_deel_public__supporting_document_templates.sql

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
        id as supporting_document_template_id,


        -- Strings
        name,
        type,
        country,

        -- Booleans
        is_active,

        -- Timestamps
        created_at,
        updated_at,

        -- Semi-Structured Data
        domains

    from {{ source('deel_public', 'supporting_document_templates') }}
    where _fivetran_deleted = false
)

select *
from final
