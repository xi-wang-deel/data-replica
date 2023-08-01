-- stg_deel_public__document_templates

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select

        --IDs
        id as document_template_id,
        worker_document_requirement_id,
        organization_id,
        creator_id,
        template_id,

        -- Strings
        name,
        description,
        type,

        -- Numerics

        -- Booeleans

        -- Dates

        -- Timestamps
        updated_at,
        created_at,
        disabled_at

    from {{ source('deel_public', 'document_templates') }}
    where _fivetran_deleted = false
)

select *
from final
