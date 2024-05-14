-- stg_deel_public__i9_sections_2.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'id',
    tags = ['hourly']
  ) }}

with final as (
    select
    -- IDs
        id,
        contract_id,
        i9_representative_invitation_id,
        reviewer_id,

        -- Strings
        representative_zip,
        employee_last_name,
        employee_middle_name,
        representative_title,
        representative_first_name,
        employee_citizenship,
        representative_city,
        supporting_document_type,
        representative_business_name,
        representative_last_name,
        representative_business_address,
        rejection_reason,
        documents_additional_info,
        representative_state,
        employee_first_name,
        status,

        -- Numerics

        -- Booleans
        _fivetran_deleted,
        -- Dates

        -- Timestamps
        rejected_at,
        created_at,
        updated_at,
        approved_at,
        _fivetran_synced

    -- Semi-structured data

    from {{ source('deel_public', 'i9_sections_2') }}
    where _fivetran_deleted = false
)

select *
from final
