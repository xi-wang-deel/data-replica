-- stg_deel_public__proof_of_address_documents.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as poa_document_id,
        profileid as profile_id,
        uploadedbyagentid as uploaded_by_agent_id,
        referencenumber as reference_number,
        originalfilename as original_file_name,
        translationkey as translation_key,
        translationcontenttype as translation_content_type,
        status,
        "TYPE",
        "KEY",
        contenttype as content_type,
        dateofissue as issued_at,
        createdat as created_at,
        updatedat as updated_at,
        null as deleted_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'proofofaddressdocuments') }}
    where _fivetran_deleted = false
)

select *
from final
