-- int_legalpad_product_questionnaire_comments.sql

{{
  config(
    materialized = 'view',
    schema = 'mobility',
    unique_key = 'comment_id',
    tags = ['legalpad_product'],
    enabled = false
  )
}}

with lp_users as (
    select
        user_id,
        user_full_name
    from {{ ref("stg_legalpad_product__users") }}
),

lp_product_comments as (
    select
        stg_legalpad_product__comments.comment_id,
        stg_legalpad_product__comments.answer_id,
        lp_users.user_id as commenter_user_id,
        lp_users.user_full_name as commenter_name,
        stg_legalpad_product__comments.message_body,
        stg_legalpad_product__comments.comment_created_at
    from
        {{ ref("stg_legalpad_product__comments") }}
        left join lp_users
            on lp_users.user_id = stg_legalpad_product__comments.user_id
),

lp_product_customeranswer as (
    select
        stg_legalpad_product__customeranswer.answer_id,
        lp_users.user_id,
        lp_users.user_full_name as beneficiary_name,
        stg_legalpad_product__customeranswer.case_id,
        stg_legalpad_product__customeranswer.form_id,
        stg_legalpad_product__customeranswer.parent_id,
        stg_legalpad_product__customeranswer.section_id,
        stg_legalpad_product__customeranswer.field_name
    from
        {{ ref("stg_legalpad_product__customeranswer") }}
        left join lp_users
            on lp_users.user_id = stg_legalpad_product__customeranswer.user_id
),

comment_to_questionnaire_join as (
    select distinct
        lp_product_comments.comment_id,
        lp_product_customeranswer.answer_id,
        lp_product_customeranswer.user_id,
        lp_product_customeranswer.beneficiary_name,
        lp_product_customeranswer.case_id,
        lp_product_customeranswer.form_id,
        lp_product_customeranswer.parent_id,
        lp_product_customeranswer.section_id,
        lp_product_customeranswer.field_name,
        lp_product_comments.commenter_user_id,
        lp_product_comments.commenter_name,
        coalesce(
            lp_product_comments.commenter_name = 'Client Success', false) as is_customer_success_comment,
        lp_product_comments.message_body,
        lp_product_comments.comment_created_at
    from
        lp_product_comments
        left join lp_product_customeranswer
            on lp_product_customeranswer.answer_id = lp_product_comments.answer_id
    order by
        lp_product_customeranswer.case_id desc, lp_product_customeranswer.answer_id asc
)

select *
from comment_to_questionnaire_join
where beneficiary_name not in {{ var("legalpad_test_users") }}
