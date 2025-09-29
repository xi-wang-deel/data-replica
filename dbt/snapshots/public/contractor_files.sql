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
    null as rejection_reason,
    approvedat as approved_at,
    status,
    documenttype as document_type,
    id as file_id,
    "_meta/op" = 'd' as _fivetran_deleted,
    flow_published_at::timestamp_tz as _fivetran_synced
from
    {{ source('deel_public_stream', 'contractorfiles') }}
where "_meta/op" != 'd'

{% endsnapshot %}
