-- stg_legalpad_product__comments.sql

{{
  config(
    materialized = 'view',
    schema = 'legalpad_product',
    tags = ['hourly', 'legalpad']
  )
}}

with source as (
    select
        -- ids
        id as comment_id,
        user_id as user_id,
        answer_id as answer_id,
        section_id as questionnaire_section_id,

        -- strings
        message as message_body,

        -- boolean
        resolved as is_resolved,

        -- dates
        created_at as comment_created_at,
        updated_at as comment_updated_at,
        deleted_at as comment_deleted_at,
        _fivetran_synced
    from {{ source('app2', 'comments_comment') }}
    where
        _fivetran_deleted = false
    )

select *
from source