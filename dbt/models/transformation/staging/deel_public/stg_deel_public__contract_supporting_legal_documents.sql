-- stg_deel_public__contract_supporting_legal_documents.sql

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
        id as contract_supporting_legal_document_id,
        contract_id,
        supporting_legal_document_id,

        -- Timestamps
        flow_published_at::timestamp_tz as updated_at

    from {{ source('deel_public_stream', 'contract_supporting_legal_documents') }}
    where "_meta/op" != 'd'
)

select *
from final
