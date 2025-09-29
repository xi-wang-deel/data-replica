-- stg_deel_public__customer_deliverable_document_types.sql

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
        id as customer_deliverable_document_type_id,

        -- Strings
        label,
        description,

        -- Booleans

        -- Timestamps
        created_at::timestamp as created_at,
        updated_at::timestamp as updated_at

    from {{ source('deel_public_stream', 'customer_deliverable_document_types') }}
    where "_meta/op" != 'd'
)

select *
from final
