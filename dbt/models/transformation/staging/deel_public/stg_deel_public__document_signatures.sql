-- stg_deel_public__document_signatures.sql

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
        id as document_signature_id,
        client_signer_profile_id,
        contractor_signer_profile_id,

        -- Strings
        client_signature,
        contractor_signature,
        client_job_title,
        contractor_job_title,

        -- Timestamps
        client_signed_at,
        contractor_signed_at,
        signed_at,
        created_at,
        updated_at

    from {{ source('deel_public', 'document_signatures') }}
    where _fivetran_deleted = false
)

select *
from final
