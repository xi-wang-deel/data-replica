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
        generation_requested_at,
        created_at,
        updated_at,
        -- Semi-structured data
        details
    from {{ source('deel_credit_control', 'credit_control_organization_documents') }}
    where _fivetran_deleted = false
)

select * from final
