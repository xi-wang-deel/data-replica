-- dim_deel_engage_answers.sql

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
        answer_id,
        hris_organization_user_id,
        question_id,
        assignment_id,
        form_submission_id,
        calibrated_by_hris_organization_user_id,
        rich_text_answer,
        answer_created_at,
        answer_updated_at,
        calibrated_at,
        answer_option_answer_id,
        answer_option_id,
        calibration_for_id,
        answer_option_answer_created_at,
        created_by_hris_organization_user_id
    from {{ ref('int_deel_engage_answers') }}
)

select * from final
