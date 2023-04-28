{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

select
    -- IDs
    id as submission_id, 
    profile_id, 
    requirement_id as contract_requirement_id,

    -- Strings
    document_type, 
    rejection_reason,
    status,
    update_notes,

    -- Timestamps
    created_at,
    approved_at,
    rejected_at,
    archived_at,
    _fivetran_deleted,
    _fivetran_synced,

    -- Semi-structured data
    filenames

from {{ active_snapshot('deel_public__eor_employee_file_submission_snapshot') }}