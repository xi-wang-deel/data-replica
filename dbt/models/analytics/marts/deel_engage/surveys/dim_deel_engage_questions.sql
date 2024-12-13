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
        question_id,
        created_by_company_user_id,
        draft_for_id,
        versioned_question_id,
        company_id,
        recent_editor_company_user_id,
        duplicated_from_id,
        question_text,
        question_description,
        created_at,
        updated_at,
        published_at
    from {{ ref('stg_deel_engage__questions') }}

)

select * from final
