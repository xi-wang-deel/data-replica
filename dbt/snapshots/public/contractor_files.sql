{% snapshot contractor_files_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = "profile_id || ' - ' || requirement_id",
    strategy = 'check',
    check_cols = 'all',
  )
}}

select 
    profileid as profile_id,
    requirementid as requirement_id,
    filename,
    createdat as created_at,
    rejectionreason as rejection_reason,
    approvedat as approved_at,
    status,
    documenttype as document_type,
    id as file_id,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'contractorfiles') }}
where _fivetran_deleted = false

{% endsnapshot %}
