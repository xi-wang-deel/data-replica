-- dim_deel_engage_answer_option_answers.sql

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
        answer_option_answers_id,
        answer_option_id,
        answer_id,
        calibration_for_id,
        created_by_company_user_id,
        created_at,
        updated_at
    from {{ ref('stg_deel_engage__answer_option_answers') }}
)

select * from final
