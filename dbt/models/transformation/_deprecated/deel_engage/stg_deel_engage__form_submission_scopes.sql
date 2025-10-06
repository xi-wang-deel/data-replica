--- stg_deel_engage__form_submission_scopes.sql

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'form_submission_scope_id',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

select
    -- IDs
    id as form_submission_scope_id,
    form_submission_id,
    scopeable_id,

    -- Strings
    scopeable_type,

    -- Timestamps
    created_at,
    updated_at,
    _fivetran_synced

from {{ source('zavvy_public','form_submission_scopes') }}
where
    _fivetran_deleted = false
