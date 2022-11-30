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
        -- IDs
        ID as comment_id,
        USER_ID as user_id,
        ANSWER_ID as answer_id,
        SECTION_ID as questionnaire_section_id,

        -- Strings
        MESSAGE as message_body,

        -- Boolean
        RESOLVED as is_resolved,

        -- Dates
        CREATED_AT as comment_created_at,
        UPDATED_AT as comment_updated_at,
        DELETED_AT as comment_deleted_at,
        _fivetran_synced
    from {{ source('app2', 'comments_comment') }}
    where
        _fivetran_deleted = false
    )
select
    *
from
    source