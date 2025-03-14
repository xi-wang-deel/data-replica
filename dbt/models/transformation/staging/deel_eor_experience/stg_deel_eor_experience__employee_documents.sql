-- stg_deel_eor_experience__employee_documents

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as employee_document_id,
        s3_file_id,
        uploader_id,
        employee_id,
        signer_id,
        approver_id,
        template_instance_id,
        eor_contract_id,

        -- Strings
        visibility,
        status,
        signature,
        sharing_details,
        requested_changes,
        approval_request_details,
        state,
        signer_type,

        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        email_sent_at,
        approved_at,
        approval_requested_at,
        signed_at,
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_eor_experience', 'employee_documents') }}
    where
        _fivetran_deleted = false
)

select *
from final
