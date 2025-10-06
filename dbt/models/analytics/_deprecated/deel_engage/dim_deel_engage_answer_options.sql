-- dim_deel_engage_answer_options.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

with final as (
    select
        answer_options_id,
        question_id,
        duplicated_from_id,
        answer_option_value,
        position,
        label,
        is_text_answer_required,
        is_text_answer_allowed,
        is_ignored_in_analytics,
        created_at,
        updated_at
    from {{ ref('stg_deel_engage__answer_options') }}
)

select * from final
