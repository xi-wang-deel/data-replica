-- stg_deel_public__worker_document_submissions.sql
{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

select
    --IDs
    id as worker_document_submission_id,
    worker_document_requirement_id,
    profile_id,
    hris_profile_id,

    --Strings
    status,

    -- Timestamps
    created_at,
    updated_at

from {{ source('deel_public', 'worker_document_submissions') }}
where not _fivetran_deleted
