--- stg_deel_engage__answer_options.sql

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'answer_options_id',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

select
    -- IDs
    id as answer_options_id,
    question_id,
    duplicated_from_id,

    --- Numerics

    value as answer_option_value,
    position,

    -- Strings
    label,

    -- Booleans
    is_text_answer_required,
    is_text_answer_allowed,
    is_ignored_in_analytics,

    -- Timestamps
    created_at,
    updated_at,

    _fivetran_synced

from {{ source('zavvy_public', 'answer_options') }}
where
    _fivetran_deleted = false
