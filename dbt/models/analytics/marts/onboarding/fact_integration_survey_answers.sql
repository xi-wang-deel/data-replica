-- fact_integration_survey_answers.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    tags = ['hourly', 'product']
) }}

select
    answer_id,
    answered_by_id,
    organization_id,
    skipped,
    created_at,
    updated_at
from {{ ref('stg_deel_public__integration_survey_answers') }}
