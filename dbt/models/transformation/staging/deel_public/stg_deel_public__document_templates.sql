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
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at,
        disabled_at::timestamp_tz as disabled_at

    from {{ source('deel_public_stream', 'document_templates') }}
    where "_meta/op" != 'd'
)

select *
from final
