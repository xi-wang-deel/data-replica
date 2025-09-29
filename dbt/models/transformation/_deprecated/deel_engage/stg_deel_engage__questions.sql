---- stg_deel_engage__questions.sql

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'question_id',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

select
    -- IDs
    id as question_id,
    created_by_company_user_id,
    draft_for_id,
    versioned_question_id,
    company_id,
    recent_editor_company_user_id,
    duplicated_from_id,

    -- Strings
    text as question_text,
    description as question_description,


    -- Timestamps
    created_at,
    updated_at,
    published_at,

    _fivetran_synced

from {{ source('zavvy_public', 'questions') }}
where
    _fivetran_deleted = false
