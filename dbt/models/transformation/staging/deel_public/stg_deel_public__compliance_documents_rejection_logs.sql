-- stg_deel_public__compliance_documents_rejection_logs.sql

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
        id as compliance_document_rejection_id,
        profile_id,
        requirement_id,
        rejected_by,

        -- Strings
        country,
        rejection_reason,
        rejection_message,
        document_sent_stage,

        -- Booleans

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_public_stream', 'compliance_documents_rejection_logs') }}
    where "_meta/op" != 'd'
)

select *
from final
