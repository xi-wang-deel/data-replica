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
        -- ids
        comment_id,
        case_id,
        form_id,
        parent_id,
        section_id,
        answer_id,

        -- strings
        field_name,
        commenter_name,
        beneficiary_name,
        message_body,

        -- booleans
        coalesce(
            commenter_name = 'Client Success', false) as is_customer_success_comment,

        -- dates
        comment_created_at
    from
        {{ ref("int_legalpad_product_questionnaire_comments") }}
    where
        comment_id is not null
)

select *
from int_questionnaire_comments
