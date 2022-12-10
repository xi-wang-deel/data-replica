-- legalpad_product_questionnaire_comments.sql

{{
  config(
    materialized = 'table',
    schema = 'product_legalpad',
    unique_key = 'comment_id',
    tags = ['legalpad']
  )
}}

with int_questionnaire_comments as (
    select
        comment_id,
        beneficiary_name,
        case_id,
        form_id,
        parent_id,
        section_id,
        field_name,
        commenter_name,
        answer_id,
        message_body,
        comment_created_at
    from
        {{ ref("int_legalpad_product_questionnaire_comments") }}
    where
        comment_id is not null
)

select *
from int_questionnaire_comments
