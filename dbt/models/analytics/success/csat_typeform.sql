{{
  config(
    materialized = 'table',
    unique_key = 'unique_record_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    tags = ['hourly']
  )
}}

select
    -- IDs
    unique_record_id,
    organization_id,
    profile_id,
    survey_id,
    question_id,
    answer_id,
    endpoint,

    -- Strings
    profile_email,
    obm_email,
    csm_email,
    manager_email,
    manager_type,
    survey_type,
    survey_score,
    question_title,
    question_category,
    answer_type,
    answer_type_category,
    answer_value,
    answer_value_text,

    -- Numerics
    answer_value_numeric,
    question_order as question_order_numeric,
    survey_score_numeric,

    -- Booleans
    is_last_submission,
    is_last_platform_rating,

    -- Dates

    -- Timestamps
    submitted_at,
    updated_at
from {{ ref('fact_csat_typeform') }}
