-- stg_deel_credit_control__organization_documents.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_credit_control',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as organization_documents_id,
        organization_id,
        document_type,
        status as organization_document_status,
        key,
        -- Strings
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        generation_requested_at::timestamp_tz as generation_requested_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        -- Semi-structured data
        parse_json(details::varchar) as details
    from {{ source('deel_credit_control_stream', 'credit_control_organization_documents') }}
    where "_meta/op" != 'd'
)

select * from final
