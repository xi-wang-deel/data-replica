-- deel_mobility_via_additional_questions.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'id',
    tags = ['hourly']
  )
}}

with final as (
    select
        id,
        assessment_id,
        question,
        answer,
        created_at,
        updated_at,
        answered_at
    from {{ ref('stg_deel_mobility__visa_immigration_assessment_questions') }}
)

select *
from final
