-- stg_deel_public__custom_fillable_documents.sql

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
        id as custom_fillable_document_id,
        profile_id,
        contract_id,
        requirement_id,
        external_instance_id,

        -- Strings
        filename,

        -- Booleans
        submitted as is_submitted,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,

    from {{ source('deel_public_stream', 'compliance_deel_fillable_documents') }}
    where "_meta/op" != 'd'
)

select *
from final
