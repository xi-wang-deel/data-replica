--- stg_deel_engage__form_submissions.sql

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'form_submissions_id',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

select
    -- IDs
    id as form_submissions_id,
    company_user_id,
    form_id,

    -- Timestamps
    created_at,
    updated_at,
    submitted_at,
    _fivetran_synced

from {{ source('zavvy_public', 'form_submissions') }}
where
    _fivetran_deleted = false
