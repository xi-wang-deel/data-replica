-- stg_deel_public__worker_document_signatures.sql
{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

select
    --IDs
    id as worker_document_signature_id,
    worker_document_requirement_id,
    profile_id,
    hris_profile_id,
    creator_id,

    --Strings
    employee_signature,
    ip,
    signature_event_type,


    -- Timestamps
    sign_date_time

from {{ source('deel_public', 'worker_document_signatures') }}
where not _fivetran_deleted
