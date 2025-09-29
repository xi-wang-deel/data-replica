--- stg_deel_engage__answer_option_answers.sql

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'answer_option_answers_id',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

select
    -- IDs
    id as answer_option_answers_id,
    answer_option_id,
    answer_id,
    calibration_for_id,
    created_by_company_user_id,

    -- Timestamps
    created_at,
    updated_at,

    _fivetran_synced

from {{ source('zavvy_public','answer_option_answers') }}
where
    _fivetran_deleted = false
