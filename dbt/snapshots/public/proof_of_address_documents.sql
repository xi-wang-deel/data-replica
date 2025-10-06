{% snapshot proof_of_address_documents_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'poa_document_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

select
    id as poa_document_id,
    profileid as profile_id,
    uploadedbyagentid as uploaded_by_agent_id,
    referencenumber as reference_number,
    originalfilename as original_file_name,
    translationkey as translation_key,
    translationcontenttype as translation_content_type,
    status,
    type,
    key,
    contenttype	as content_type,
    dateofissue	as issued_at,
    createdat as created_at,
    updatedat as updated_at,
    null as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'proofofaddressdocuments') }}

{% endsnapshot %}
