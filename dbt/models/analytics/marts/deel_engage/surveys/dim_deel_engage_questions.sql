-- dim_deel_engage_questions.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'engage']
  )
}}

with final as (
    select
        unique_key,
        question_id,
        created_by_hris_organization_user_id,
        versioned_question_id,
        recent_editor_hris_organization_user_id,
        organization_id,
        published_by_hris_organization_user_id,
        duplicated_from_id,
        text,
        description,
        published_at,
        question_updated_at,
        question_created_at,
        answer_option_id,
        label,
        value,
        position,
        is_text_answer_allowed,
        is_text_answer_required,
        is_ignored_in_analytics,
        answer_option_created_at,
        answer_option_updated_at
    from {{ ref('int_deel_engage_questions') }}

)

select * from final
