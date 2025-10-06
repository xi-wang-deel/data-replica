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
        email_sent_at::timestamp_ntz as email_sent_at,
        approved_at::timestamp_tz as approved_at,
        approval_requested_at::timestamp_tz as approval_requested_at,
        signed_at::timestamp_tz as signed_at,
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at

        -- Semi-structured data

    from {{ source('deel_eor_experience_stream', 'employee_documents') }}
    where
        "_meta/op" != 'd'
)

select *
from final
