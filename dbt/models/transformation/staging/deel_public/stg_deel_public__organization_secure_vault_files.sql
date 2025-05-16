-- stg_deel_public__organization_secure_vault_files.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}


select

    -- IDs
    id as secure_vault_file_id,
    organization_id,
    file_id,
    deleted_by_id,
    organization_documents_folder_id,

    -- Strings

    -- Numerics

    -- Booleans

    -- Timestamps
    created_at,
    last_downloaded_at,
    deleted_at

    -- Semi-structured data

from {{ source('deel_public', 'organization_secure_vault_files') }}
where _fivetran_deleted = 'false'
